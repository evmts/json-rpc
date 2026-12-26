const std = @import("std");

// Although this function looks imperative, it does not perform the build
// directly and instead it mutates the build graph (`b`) that will be then
// executed by an external runner. The functions in `std.Build` implement a DSL
// for defining build steps and express dependencies between them, allowing the
// build runner to parallelize the build automatically (and the cache system to
// know when a step doesn't need to be re-run).
pub fn build(b: *std.Build) void {
    // Standard target options allow the person running `zig build` to choose
    // what target to build for. Here we do not override the defaults, which
    // means any target is allowed, and the default is native. Other options
    // for restricting supported target set are available.
    const target = b.standardTargetOptions(.{});
    // Standard optimization options allow the person running `zig build` to select
    // between Debug, ReleaseSafe, ReleaseFast, and ReleaseSmall. Here we do not
    // set a preferred release mode, allowing the user to decide how to optimize.
    _ = b.standardOptimizeOption(.{});
    // It's also possible to define more custom flags to toggle optional features
    // of this build script using `b.option()`. All defined flags (including
    // target and optimize options) will be listed when running `zig build --help`
    // in this directory.

    // This creates a module, which represents a collection of source files alongside
    // some compilation options, such as optimization mode and linked system libraries.
    // Zig modules are the preferred way of making Zig code available to consumers.
    // addModule defines a module that we intend to make available for importing
    // to our consumers. We must give it a name because a Zig package can expose
    // multiple modules and consumers will need to be able to specify which
    // module they want to access.
    const mod = b.addModule("specs", .{
        // The root source file is the "entry point" of this module. Users of
        // this module will only be able to access public declarations contained
        // in this file, which means that if you have declarations that you
        // intend to expose to consumers that were defined in other files part
        // of this module, you will have to make sure to re-export them from
        // the root file.
        .root_source_file = b.path("src/root.zig"),
        // Later on we'll use this module as the root module of a test executable
        // which requires us to specify a target.
        .target = target,
    });

    // Creates an executable that will run `test` blocks from the provided module.
    const mod_tests = b.addTest(.{
        .root_module = mod,
    });

    // A run step that will run the test executable.
    const run_mod_tests = b.addRunArtifact(mod_tests);

    // A top level step for running all tests.
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);

    // Just like flags, top level steps are also listed in the `--help` menu.
    //
    // The Zig build system is entirely implemented in userland, which means
    // that it cannot hook into private compiler APIs. All compilation work
    // orchestrated by the build system will result in other Zig compiler
    // subcommands being invoked with the right flags defined. You can observe
    // these invocations when one fails (or you pass a flag to increase
    // verbosity) to validate assumptions and diagnose problems.
    //
    // Lastly, the Zig build system is relatively simple and self-contained,
    // and reading its source code will allow you to master it.

    // Clean step - removes generated code in src/ but preserves src/types/
    const clean_step = b.step("clean", "Remove generated code (preserves src/types/)");
    const clean_exe = b.addExecutable(.{
        .name = "clean",
        .root_module = b.addModule("clean_mod", .{
            .root_source_file = b.path("tools/clean.zig"),
            .target = target,
        }),
    });
    const run_clean = b.addRunArtifact(clean_exe);
    clean_step.dependOn(&run_clean.step);

    // Generate step - generates method JSON files from OpenRPC spec
    const generate_mod = b.addModule("generate_mod", .{
        .root_source_file = b.path("tools/generate.zig"),
        .target = target,
    });
    const generate_exe = b.addExecutable(.{
        .name = "generate",
        .root_module = generate_mod,
    });
    const run_generate = b.addRunArtifact(generate_exe);
    const generate_step = b.step("generate", "Generate method JSON files from OpenRPC spec");
    generate_step.dependOn(&run_generate.step);

    // Compile consumers only after the staged generation has finished, even
    // when generate and test are selected in one invocation. Clean remains
    // a separate maintenance command and is never part of regeneration.
    mod_tests.step.dependOn(generate_step);

    // Test the generator's own helpers as part of the main test step
    const generate_tests = b.addTest(.{
        .root_module = generate_mod,
    });
    const run_generate_tests = b.addRunArtifact(generate_tests);
    test_step.dependOn(&run_generate_tests.step);

    // Unit tests for the TypeScript declaration emitter
    const typescript_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/typescript.zig"),
            .target = target,
        }),
    });
    test_step.dependOn(&b.addRunArtifact(typescript_tests).step);

    // Test JavaScript step
    const test_js_step = b.step("test-js", "Run JavaScript tests");
    const run_bun_test = b.addSystemCommand(&.{ "bun", "test", "src" });
    run_bun_test.step.dependOn(generate_step);
    run_bun_test.setCwd(b.path("."));
    test_js_step.dependOn(&run_bun_test.step);

    // Add JavaScript tests to main test step
    test_step.dependOn(test_js_step);
}
