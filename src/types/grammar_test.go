package types

import (
	"regexp"
	"regexp/syntax"
	"sort"
	"testing"
	"unicode/utf8"
)

// A deterministic contract independent of the regexp syntax. States 0 and 1
// consume "0x", 2 is the first digit position, and higher states count digits
// for fixed widths. Unbounded values loop instead of counting.
type hexLanguage struct {
	width     int
	mixedCase bool
	quantity  bool
}

const (
	dead     = -1
	zeroOnly = -2
)

func (g hexLanguage) step(state int, r rune) int {
	switch state {
	case dead, zeroOnly:
		return dead
	case 0:
		if r == '0' {
			return 1
		}
		return dead
	case 1:
		if r == 'x' {
			return 2
		}
		return dead
	}
	if !(r >= '0' && r <= '9' || r >= 'a' && r <= 'f' || g.mixedCase && r >= 'A' && r <= 'F') {
		return dead
	}
	if g.width > 0 {
		if state == g.width+2 {
			return dead
		}
		return state + 1
	}
	if g.quantity && state == 2 && r == '0' {
		return zeroOnly
	}
	return 3
}

func (g hexLanguage) accepts(state int) bool {
	if g.width > 0 {
		return state == g.width+2
	}
	if g.quantity {
		return state == zeroOnly || state == 3
	}
	return state >= 2
}

// Compile only the body after verifying both absolute anchors. Reject any
// instruction outside this checker's supported regular-expression fragment.
func anchoredBody(t *testing.T, pattern string) (*syntax.Prog, []rune) {
	t.Helper()
	re, err := syntax.Parse(pattern, syntax.Perl)
	if err != nil {
		t.Fatal(err)
	}
	n := len(re.Sub)
	if re.Op != syntax.OpConcat || n < 3 || re.Sub[0].Op != syntax.OpBeginText || re.Sub[n-1].Op != syntax.OpEndText {
		t.Fatalf("expected absolute anchors in %q", pattern)
	}
	re.Sub = re.Sub[1 : n-1]
	prog, err := syntax.Compile(re.Simplify())
	if err != nil {
		t.Fatal(err)
	}

	// Split at each range boundary of BOTH machines. Every rune in the
	// resulting interval takes exactly the same transitions as its first rune.
	bounds := map[rune]bool{0: true}
	split := func(lo, hi rune) {
		bounds[lo] = true
		if hi < utf8.MaxRune {
			bounds[hi+1] = true
		}
	}
	split('0', '0')
	split('1', '9')
	split('a', 'f')
	split('A', 'F')
	split('x', 'x')
	for _, inst := range prog.Inst {
		switch inst.Op {
		case syntax.InstAlt, syntax.InstCapture, syntax.InstNop, syntax.InstMatch, syntax.InstFail:
		case syntax.InstRune, syntax.InstRune1:
			if syntax.Flags(inst.Arg)&syntax.FoldCase != 0 {
				t.Fatal("unsupported case folding")
			}
			if len(inst.Rune) == 1 {
				split(inst.Rune[0], inst.Rune[0])
			} else {
				for i := 0; i < len(inst.Rune); i += 2 {
					split(inst.Rune[i], inst.Rune[i+1])
				}
			}
		default:
			t.Fatalf("unsupported instruction %v in %q", inst.Op, pattern)
		}
	}
	var alphabet []rune
	for r := range bounds {
		alphabet = append(alphabet, r)
	}
	sort.Slice(alphabet, func(i, j int) bool { return alphabet[i] < alphabet[j] })
	return prog, alphabet
}

// The regexp machine is a set of active instructions closed under all
// transitions that consume no input. A byte per instruction gives each
// reachable subset a unique comparable key.
func include(prog *syntax.Prog, active []byte, pc uint32) {
	if active[pc] != 0 {
		return
	}
	active[pc] = 1
	inst := &prog.Inst[pc]
	switch inst.Op {
	case syntax.InstAlt:
		include(prog, active, inst.Arg)
		fallthrough
	case syntax.InstCapture, syntax.InstNop:
		include(prog, active, inst.Out)
	}
}

func distinguish(t *testing.T, pattern string, grammar hexLanguage) (string, bool) {
	t.Helper()
	prog, alphabet := anchoredBody(t, pattern)
	type pair struct {
		active string
		state  int
	}
	type visit struct {
		pair
		prefix string
	}
	initial := make([]byte, len(prog.Inst))
	include(prog, initial, uint32(prog.Start))
	start := pair{string(initial), 0}
	queue := []visit{{start, ""}}
	seen := map[pair]bool{start: true}
	for len(queue) > 0 {
		current := queue[0]
		queue = queue[1:]
		match := false
		for pc, inst := range prog.Inst {
			if current.active[pc] != 0 && inst.Op == syntax.InstMatch {
				match = true
			}
		}
		if match != grammar.accepts(current.state) {
			return current.prefix, true
		}
		for _, r := range alphabet {
			next := make([]byte, len(prog.Inst))
			for pc, inst := range prog.Inst {
				if current.active[pc] != 0 && (inst.Op == syntax.InstRune || inst.Op == syntax.InstRune1) && inst.MatchRune(r) {
					include(prog, next, inst.Out)
				}
			}
			key := pair{string(next), grammar.step(current.state, r)}
			if !seen[key] {
				seen[key] = true
				queue = append(queue, visit{key, current.prefix + string(r)})
			}
		}
	}
	// Every successor of every reachable pair was visited. Acceptance now
	// agrees after every finite input, including cycles of arbitrary length.
	t.Logf("%d reachable pairs across %d rune classes", len(seen), len(alphabet))
	return "", false
}

func TestWirePatternLanguages(t *testing.T) {
	for _, tc := range []struct {
		name     string
		pattern  *regexp.Regexp
		contract hexLanguage
		mutant   string
	}{
		{"Address", addressPattern, hexLanguage{width: 40, mixedCase: true}, `^0x[0-9a-fA-F]{39}$`},
		{"Hash", hashPattern, hexLanguage{width: 64}, `^0x[0-9a-fA-F]{64}$`},
		{"Quantity", quantityPattern, hexLanguage{quantity: true}, `^0x[0-9a-f]+$`},
		{"Data", dataPattern, hexLanguage{}, `^0x[0-9a-f]+$`},
	} {
		t.Run(tc.name, func(t *testing.T) {
			if word, found := distinguish(t, tc.pattern.String(), tc.contract); found {
				t.Fatalf("%s disagrees with the contract on %q", tc.pattern, word)
			}
			word, found := distinguish(t, tc.mutant, tc.contract)
			if !found || regexp.MustCompile(tc.mutant).MatchString(word) == tc.pattern.MatchString(word) {
				t.Fatalf("no distinguishing witness against %s", tc.mutant)
			}
		})
	}
}
