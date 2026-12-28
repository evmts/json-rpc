const std = @import("std");
const outputs = @import("outputs.zig");
const wire = @import("schema.zig");
const typescript = @import("typescript.zig");

const MethodInfo = struct {
    name: []const u8,
    namespace: []const u8,
    method_part: []const u8,
    json_value: std.json.Value,
};

const Value = std.json.Value;

fn validateSchema(schema: Value) error{InvalidSchema}!void {
    if (schema != .object) return error.InvalidSchema;
    for ([_][]const u8{ "pattern", "title" }) |key| {
        if (schema.object.get(key)) |field| {
            if (field != .string) return error.InvalidSchema;
        }
    }
    for ([_][]const u8{ "type", "required", "enum" }) |key| {
        const field = schema.object.get(key) orelse continue;
        if (std.mem.eql(u8, key, "type") and field == .string) continue;
        if (field != .array) return error.InvalidSchema;
        if (!std.mem.eql(u8, key, "enum")) {
            for (field.array.items) |item| {
                if (item != .string) return error.InvalidSchema;
            }
        }
    }
    for ([_][]const u8{ "oneOf", "anyOf", "allOf" }) |key| {
        const members = schema.object.get(key) orelse continue;
        if (members != .array or members.array.items.len == 0) return error.InvalidSchema;
        for (members.array.items) |child| try validateSchema(child);
    }
    for ([_][]const u8{ "properties", "patternProperties" }) |key| {
        const fields = schema.object.get(key) orelse continue;
        if (fields != .object) return error.InvalidSchema;
        for (fields.object.values()) |child| try validateSchema(child);
    }
    if (schema.object.get("items")) |items| try validateSchema(items);
    if (schema.object.get("additionalProperties")) |extra| {
        if (extra != .bool) try validateSchema(extra);
    }
}

fn validateMethod(arena: std.mem.Allocator, method: Value) ![]const u8 {
    if (method != .object) return error.InvalidMethod;
    const name = method.object.get("name") orelse return error.MissingMethodName;
    if (name != .string) return error.InvalidMethodName;
    var parts = std.mem.splitScalar(u8, name.string, '_');
    const ns = parts.next() orelse return error.InvalidMethodName;
    const part = parts.rest();
    if (!outputs.isNamespace(ns) or part.len == 0) return error.InvalidMethodName;
    for (part) |c| {
        if (!std.ascii.isAlphanumeric(c) and c != '_') return error.InvalidMethodName;
    }
    errdefer std.debug.print("Invalid OpenRPC method {s}\n", .{name.string});
    if (method.object.get("summary")) |summary| {
        if (summary != .string) return error.InvalidSummary;
    }
    const params = method.object.get("params") orelse return error.MissingParams;
    if (params != .array) return error.InvalidParams;
    var zig_names = std.StringHashMap(void).init(arena);
    var go_names = std.StringHashMap(void).init(arena);
    var labels = std.StringHashMap(void).init(arena);
    for (params.array.items, 0..) |param, i| {
        errdefer std.debug.print("Invalid parameter {d}\n", .{i});
        if (param != .object) return error.InvalidParameter;
        const field = param.object.get("name") orelse return error.MissingParameterName;
        if (field != .string) return error.InvalidParameterName;
        if (param.object.get("required")) |required| {
            if (required != .bool) return error.InvalidRequired;
        }
        try validateSchema(param.object.get("schema") orelse return error.MissingSchema);
        var label: std.Io.Writer.Allocating = .init(arena);
        try typescript.writeLabel(&label.writer, field.string);
        if ((try zig_names.getOrPut(try toSnakeCase(arena, field.string))).found_existing or
            (try go_names.getOrPut(try toPascalCase(arena, field.string))).found_existing or
            (try labels.getOrPut(label.written())).found_existing)
            return error.DuplicateParameter;
    }
    const result = method.object.get("result") orelse return error.MissingResult;
    if (result != .object) return error.InvalidResult;
    try validateSchema(result.object.get("schema") orelse return error.MissingSchema);
    return name.string;
}

fn validateDocument(allocator: std.mem.Allocator, root: Value) !std.json.Array {
    if (root != .object) return error.InvalidDocument;
    const methods = root.object.get("methods") orelse return error.NoMethodsFound;
    if (methods != .array or methods.array.items.len == 0) return error.InvalidMethods;
    var scratch = std.heap.ArenaAllocator.init(allocator);
    defer scratch.deinit();
    const arena = scratch.allocator();
    var names = std.StringHashMap(void).init(arena);
    var aliases = std.StringHashMap(void).init(arena);
    for (methods.array.items, 0..) |method, i| {
        errdefer std.debug.print("Invalid methods[{d}]\n", .{i});
        const name = try validateMethod(arena, method);
        // A method such as eth_1 and eth_param1 would both export eth.Param1.
        const split = std.mem.indexOfScalar(u8, name, '_').?;
        const alias = try toPascalCase(arena, name[split + 1 ..]);
        const qualified = try std.fmt.allocPrint(arena, "{s}.{s}", .{ name[0..split], alias });
        if ((try aliases.getOrPut(qualified)).found_existing) return error.DuplicateMethod;
        // Case-insensitive filesystems and PascalCase Go constants must agree.
        const normalized = try toPascalCase(arena, name);
        for (normalized) |*c| c.* = std.ascii.toLower(c.*);
        if ((try names.getOrPut(normalized)).found_existing) return error.DuplicateMethod;
    }
    return methods.array;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const io = init.io;

    // Read the OpenRPC specification
    const spec_content = std.Io.Dir.cwd().readFileAlloc(
        io,
        "execution-apis/openrpc.json",
        allocator,
        .limited(100 * 1024 * 1024),
    ) catch |err| {
        std.debug.print("Cannot read execution-apis/openrpc.json. Build the pinned specification with bun run build:spec in execution-apis first.\n", .{});
        return err;
    };
    defer allocator.free(spec_content);

    // Parse JSON
    const parsed = try std.json.parseFromSlice(std.json.Value, allocator, spec_content, .{});
    defer parsed.deinit();

    try generate(io, allocator, std.Io.Dir.cwd(), parsed.value);
}

fn generate(io: std.Io, allocator: std.mem.Allocator, root: std.Io.Dir, document: Value) !void {
    const methods_array = try validateDocument(allocator, document);
    const stage = try outputs.begin(io, root);
    var keep = false;
    const result = emitAndInstall(io, allocator, root, stage, methods_array, &keep);
    try outputs.finish(io, root, stage, keep);
    try result;
}

fn emitAndInstall(io: std.Io, allocator: std.mem.Allocator, root: std.Io.Dir, stage: std.Io.Dir, methods_array: std.json.Array, keep: *bool) !void {
    std.debug.print("Processing {d} methods...\n", .{methods_array.items.len});

    // Collect methods by namespace
    var namespaces = std.StringHashMap(std.ArrayList(MethodInfo)).init(allocator);
    defer {
        var it = namespaces.valueIterator();
        while (it.next()) |list| {
            list.deinit(allocator);
        }
        namespaces.deinit();
    }

    // First pass: collect methods by namespace
    for (methods_array.items) |method| {
        const method_name = method.object.get("name").?.string;

        // Split method name by underscore to get namespace and method
        var parts = std.mem.splitScalar(u8, method_name, '_');
        const namespace = parts.next() orelse continue;
        const method_part = parts.rest();

        const gop = try namespaces.getOrPut(namespace);
        if (!gop.found_existing) {
            gop.value_ptr.* = .empty;
        }

        try gop.value_ptr.append(allocator, .{
            .name = method_name,
            .namespace = namespace,
            .method_part = method_part,
            .json_value = method,
        });
    }

    // Second pass: generate files for each method
    var ns_it = namespaces.iterator();
    while (ns_it.next()) |entry| {
        const namespace = entry.key_ptr.*;
        const method_list = entry.value_ptr.*;

        for (method_list.items) |method_info| {
            const method = method_info.json_value;
            const method_name = method_info.name;
            const method_part = method_info.method_part;

            // Create method directory inside namespace (recursive)
            const method_dir_path = try std.fmt.allocPrint(allocator, "src/{s}/{s}", .{ namespace, method_part });
            defer allocator.free(method_dir_path);

            try stage.createDirPath(io, method_dir_path);

            // Write JSON spec file
            const json_path = try std.fmt.allocPrint(allocator, "src/{s}/{s}/{s}.json", .{ namespace, method_part, method_name });
            defer allocator.free(json_path);

            const json_file = try stage.createFile(io, json_path, .{});
            defer json_file.close(io);

            // Write JSON by formatting the method value using the standard library
            const json_str = try std.json.Stringify.valueAlloc(allocator, method, .{});
            defer allocator.free(json_str);
            try json_file.writeStreamingAll(io, json_str);

            // Write Zig struct file
            const struct_name = try toPascalCase(allocator, method_name);
            defer allocator.free(struct_name);

            const zig_path = try std.fmt.allocPrint(allocator, "src/{s}/{s}/{s}.zig", .{ namespace, method_part, method_name });
            defer allocator.free(zig_path);

            const zig_file = try stage.createFile(io, zig_path, .{});
            defer zig_file.close(io);

            try generateZigStruct(io, allocator, method, struct_name, method_name, zig_file);

            // Write JavaScript file with JSDoc
            const js_path = try std.fmt.allocPrint(allocator, "src/{s}/{s}/{s}.js", .{ namespace, method_part, method_name });
            defer allocator.free(js_path);

            const js_file = try stage.createFile(io, js_path, .{});
            defer js_file.close(io);

            try generateJavaScriptWithJSDoc(io, method, method_name, js_file);

            // Write TypeScript declaration file
            const dts_path = try std.fmt.allocPrint(allocator, "src/{s}/{s}/{s}.d.ts", .{ namespace, method_part, method_name });
            defer allocator.free(dts_path);

            const dts_file = try stage.createFile(io, dts_path, .{});
            defer dts_file.close(io);

            var dts_buffer: [4096]u8 = undefined;
            var dts_writer = dts_file.writer(io, &dts_buffer);
            try typescript.writeMethod(&dts_writer.interface, method);
            try dts_writer.interface.flush();

            // Write Go file
            const go_path = try std.fmt.allocPrint(allocator, "src/{s}/{s}/{s}.go", .{ namespace, method_part, method_name });
            defer allocator.free(go_path);

            const go_file = try stage.createFile(io, go_path, .{});
            defer go_file.close(io);

            try generateGoStruct(io, allocator, method, struct_name, method_name, go_file);

            std.debug.print("Created: {s}, {s}, {s}, {s}, and {s}\n", .{ json_path, zig_path, js_path, dts_path, go_path });
        }

        // Generate methods.js, methods.d.ts, methods.zig, and methods.go for this namespace
        try generateNamespaceMethodsJS(io, stage, allocator, namespace, method_list.items);
        try generateNamespaceMethodsDts(io, stage, allocator, namespace, method_list.items);
        try generateNamespaceMethodsZig(io, stage, allocator, namespace, method_list.items);
        try generateNamespaceMethodsGo(io, stage, allocator, namespace, method_list.items);
    }

    // src/root.zig imports all supported namespaces even for a partial spec.
    // Keep empty modules out of the generated method unions and registries.
    inline for (outputs.namespaces) |ns| {
        if (!namespaces.contains(ns)) {
            try stage.createDirPath(io, "src/" ++ ns);
            const file = try stage.createFile(io, "src/" ++ ns ++ "/methods.zig", .{});
            defer file.close(io);
            try file.writeStreamingAll(io, "pub const Methods = struct {};\n");
        }
    }

    // Generate root JsonRpc.js, JsonRpc.d.ts, and JsonRpc.zig
    var namespace_list: std.ArrayList([]const u8) = .empty;
    defer namespace_list.deinit(allocator);

    var ns_keys = namespaces.keyIterator();
    while (ns_keys.next()) |ns| {
        try namespace_list.append(allocator, ns.*);
    }

    try generateRootJsonRpcJS(io, stage, allocator, namespace_list.items);
    try generateRootJsonRpcDts(io, stage, allocator, namespace_list.items);
    try generateRootJsonRpcZig(io, stage, allocator, namespace_list.items);
    try generateRootJsonRpcGo(io, stage, namespace_list.items);

    try outputs.install(io, root, stage, keep);
    std.debug.print("\nDone! Processed {d} methods across {d} namespaces.\n", .{ methods_array.items.len, namespaces.count() });
}

/// Joins words into PascalCase. Any non-alphanumeric character separates words.
fn toPascalCase(allocator: std.mem.Allocator, str: []const u8) ![]u8 {
    var result: std.ArrayList(u8) = .empty;
    defer result.deinit(allocator);

    var capitalize_next = true;
    for (str) |c| {
        if (!std.ascii.isAlphanumeric(c)) {
            capitalize_next = true;
        } else if (capitalize_next) {
            try result.append(allocator, std.ascii.toUpper(c));
            capitalize_next = false;
        } else {
            try result.append(allocator, c);
        }
    }

    if (result.items.len == 0 or std.ascii.isDigit(result.items[0]) or
        std.mem.eql(u8, result.items, "MarshalJSON") or std.mem.eql(u8, result.items, "UnmarshalJSON"))
        return std.fmt.allocPrint(allocator, "Param{s}", .{result.items});
    return result.toOwnedSlice(allocator);
}

fn generateZigStruct(io: std.Io, allocator: std.mem.Allocator, method: std.json.Value, struct_name: []const u8, method_name: []const u8, file: std.Io.File) !void {
    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    // Write imports
    try writer.writeAll("const std = @import(\"std\");\n");
    try writer.writeAll("const types = @import(\"../../types.zig\");\n\n");

    // Write summary as doc comment
    if (method.object.get("summary")) |summary| {
        if (summary == .string) {
            try writer.writeAll("/// ");
            try typescript.writeCommentText(writer, summary.string);
            try writer.writeAll("\n");
        }
    }

    try writer.writeAll("///\n/// Implements the `");
    try writer.writeAll(method_name);
    try writer.writeAll("` JSON-RPC method.\n");
    try writer.print("pub const {s} = @This();\n\n", .{struct_name});

    // Export method name
    try writer.writeAll("/// The JSON-RPC method name\n");
    try writer.writeAll("pub const method = \"");
    try writer.writeAll(method_name);
    try writer.writeAll("\";\n\n");

    // Generate Params struct
    if (method.object.get("params")) |params| {
        if (params == .array) {
            try generateParamsStruct(allocator, params.array, method_name, writer);
        }
    }

    // Generate Result struct
    if (method.object.get("result")) |result| {
        try generateResultStruct(allocator, result, method_name, writer);
    }

    // Write accumulated output to file
    try writer.flush();
}

fn generateParamsStruct(allocator: std.mem.Allocator, params: std.json.Array, method_name: []const u8, writer: anytype) !void {
    try writer.writeAll("/// Parameters for `");
    try writer.writeAll(method_name);
    try writer.writeAll("`\n");
    try writer.writeAll("pub const Params = struct {\n");

    const min = wire.minArity(params.items);
    for (params.items, 0..) |param, i| {
        const schema = param.object.get("schema").?;
        if (schema.object.get("title")) |title| {
            try writer.writeAll("    /// ");
            try typescript.writeCommentText(writer, title.string);
            try writer.writeAll("\n");
        }
        const field_name = try toSnakeCase(allocator, param.object.get("name").?.string);
        defer allocator.free(field_name);
        try writer.print("    {s}: ", .{field_name});
        if (i >= min) try writer.writeAll("?");
        try wire.writeType(writer, schema, .zig);
        if (i >= min) try writer.writeAll(" = null");
        try writer.writeAll(",\n");
    }

    // If params is empty, handle unused parameter warnings
    if (params.items.len == 0) {
        try writer.writeAll("\n    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {\n");
        try writer.writeAll("        _ = self;\n");
        try writer.writeAll("        try jws.beginArray();\n        try jws.endArray();\n");
        try writer.writeAll("    }\n\n");
        try writer.writeAll("    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {\n");
        try writer.writeAll("        _ = allocator;\n");
        try writer.writeAll("        if (source != .array or source.array.items.len != 0) return error.UnexpectedToken;\n");
        try writer.writeAll("        _ = options;\n");
        try writer.writeAll("        return Params{};\n");
        try writer.writeAll("    }\n");
    } else {
        try writer.writeAll("\n    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {\n");
        try writer.writeAll("        try jws.beginArray();\n");

        for (params.items, 0..) |_, i| {
            const param = params.items[i];
            const param_name = param.object.get("name").?.string;
            const field_name = try toSnakeCase(allocator, param_name);
            defer allocator.free(field_name);

            if (i >= min) {
                if (i > min) {
                    const prev = try toSnakeCase(allocator, params.items[i - 1].object.get("name").?.string);
                    defer allocator.free(prev);
                    try writer.print("        if (self.{s} == null and self.{s} != null) return error.WriteFailed;\n", .{ prev, field_name });
                }
                try writer.print("        if (self.{s}) |value| try jws.write(value);\n", .{field_name});
            } else {
                try writer.print("        try jws.write(self.{s});\n", .{field_name});
            }
        }

        try writer.writeAll("        try jws.endArray();\n");
        try writer.writeAll("    }\n\n");

        try writer.writeAll("    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {\n");
        try writer.writeAll("        if (source != .array) return error.UnexpectedToken;\n");
        if (min == params.items.len) {
            try writer.print("        if (source.array.items.len != {d}) return error.UnexpectedToken;\n\n", .{min});
        } else if (min == 0) {
            try writer.print("        if (source.array.items.len > {d}) return error.UnexpectedToken;\n\n", .{params.items.len});
        } else {
            try writer.print("        if (source.array.items.len < {d} or source.array.items.len > {d}) return error.UnexpectedToken;\n\n", .{ min, params.items.len });
        }
        try writer.writeAll("        return Params{\n");

        for (params.items, 0..) |_, i| {
            const param = params.items[i];
            const param_name = param.object.get("name").?.string;
            const field_name = try toSnakeCase(allocator, param_name);
            defer allocator.free(field_name);

            const schema = param.object.get("schema").?;
            try writer.print("            .{s} = ", .{field_name});
            if (i >= min) try writer.print("if (source.array.items.len > {d}) ", .{i});
            try writer.writeAll("try std.json.innerParseFromValue(");
            try wire.writeType(writer, schema, .zig);
            try writer.print(", allocator, source.array.items[{d}], options)", .{i});
            if (i >= min) try writer.writeAll(" else null");
            try writer.writeAll(",\n");
        }

        try writer.writeAll("        };\n");
        try writer.writeAll("    }\n");
    }
    try writer.writeAll("};\n\n");
}

fn generateResultStruct(allocator: std.mem.Allocator, result: std.json.Value, method_name: []const u8, writer: anytype) !void {
    _ = allocator;

    try writer.writeAll("/// Result for `");
    try writer.writeAll(method_name);
    try writer.writeAll("`\n");
    try writer.writeAll("pub const Result = struct {\n");

    const schema = result.object.get("schema").?;

    if (schema.object.get("title")) |title| {
        try writer.writeAll("    /// ");
        try typescript.writeCommentText(writer, title.string);
        try writer.writeAll("\n");
    }

    try writer.writeAll("    value: ");
    try wire.writeType(writer, schema, .zig);
    try writer.writeAll(",\n\n");

    try writer.writeAll("    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {\n");
    try writer.writeAll("        try jws.write(self.value);\n");
    try writer.writeAll("    }\n\n");

    try writer.writeAll("    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {\n");
    try writer.writeAll("        return Result{\n");
    try writer.writeAll("            .value = try std.json.innerParseFromValue(");
    try wire.writeType(writer, schema, .zig);
    try writer.writeAll(", allocator, source, options),\n");
    try writer.writeAll("        };\n");
    try writer.writeAll("    }\n");
    try writer.writeAll("};\n");
}

/// Joins words with `_` and lowercases them. OpenRPC parameter names are free
/// text such as "Block hash", so each run of non-alphanumeric characters
/// becomes one separator.
fn toSnakeCase(allocator: std.mem.Allocator, str: []const u8) ![]u8 {
    var result: std.ArrayList(u8) = .empty;
    defer result.deinit(allocator);

    var word_ended = false;
    for (str) |c| {
        if (!std.ascii.isAlphanumeric(c)) {
            word_ended = true;
            continue;
        }
        if (word_ended and result.items.len > 0) try result.append(allocator, '_');
        word_ended = false;
        try result.append(allocator, std.ascii.toLower(c));
    }

    if (result.items.len == 0) return allocator.dupe(u8, "param");
    if (std.ascii.isDigit(result.items[0]) or std.zig.Token.getKeyword(result.items) != null or
        std.mem.eql(u8, result.items, "type") or std.mem.eql(u8, result.items, "void"))
        return std.fmt.allocPrint(allocator, "_{s}", .{result.items});
    return result.toOwnedSlice(allocator);
}

fn generateJavaScriptWithJSDoc(io: std.Io, method: std.json.Value, method_name: []const u8, file: std.Io.File) !void {
    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    // Write file overview
    try writer.writeAll("/**\n");
    try writer.writeAll(" * @fileoverview ");
    try writer.writeAll(method_name);
    try writer.writeAll(" JSON-RPC method\n");
    try writer.writeAll(" */\n\n");

    // Refer to the declaration emitter's positional tuples and result types.
    // Preserve upstream examples only in the raw JSON documents.
    try writer.writeAll("/**\n");
    if (method.object.get("summary")) |summary| {
        try writer.writeAll(" * ");
        try typescript.writeCommentText(writer, summary.string);
        try writer.writeAll("\n *\n");
    }
    try writer.print(" * @typedef {{import('../../JsonRpc.js').JsonRpcParams<'{s}'>}} Params\n", .{method_name});
    try writer.print(" * @typedef {{import('../../JsonRpc.js').JsonRpcResult<'{s}'>}} Result\n", .{method_name});
    try writer.writeAll(" */\n\n/** The JSON-RPC method name */\n");
    try writer.print("export const method = '{s}'\n", .{method_name});
    try writer.flush();
}

fn generateNamespaceMethodsJS(io: std.Io, stage: std.Io.Dir, allocator: std.mem.Allocator, namespace: []const u8, methods: []const MethodInfo) !void {
    const path = try std.fmt.allocPrint(allocator, "src/{s}/methods.js", .{namespace});
    defer allocator.free(path);

    const file = try stage.createFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    // Write header
    const ns_pascal = try toPascalCase(allocator, namespace);
    defer allocator.free(ns_pascal);

    try writer.print(
        \\/**
        \\ * {s} JSON-RPC Methods
        \\ *
        \\ * This module provides a type-safe mapping of {s} namespace methods to their types.
        \\ * All imports are kept separate to maintain tree-shakability.
        \\ */
        \\
        \\
    , .{ ns_pascal, namespace });

    // Generate imports
    try writer.writeAll("// Method imports - each import is separate for tree-shaking\n");
    for (methods) |m| {
        try writer.print("import * as {s} from './{s}/{s}.js'\n", .{ m.name, m.method_part, m.name });
    }
    try writer.writeAll("\n");

    // Generate enum (object-as-const pattern)
    try writer.print(
        \\/**
        \\ * Method name enum - provides string literals for each method
        \\ *
        \\ * @typedef {{(typeof {s}Method)[keyof typeof {s}Method]}} {s}Method
        \\ */
        \\export const {s}Method = {{
        \\
    , .{ ns_pascal, ns_pascal, ns_pascal, ns_pascal });

    for (methods) |m| {
        try writer.print("  {s}: '{s}',\n", .{ m.name, m.name });
    }

    try writer.writeAll("}\n\n");

    // Re-export individual method modules for direct access (tree-shakable)
    try writer.writeAll("// Re-export individual method modules for direct access (tree-shakable)\n");
    try writer.writeAll("export {\n");

    for (methods, 0..) |m, i| {
        try writer.print("  {s}", .{m.name});
        if (i < methods.len - 1) try writer.writeAll(",\n") else try writer.writeAll(",\n");
    }

    try writer.writeAll("}\n");

    try writer.flush();
    std.debug.print("Generated {s}\n", .{path});
}

fn generateNamespaceMethodsDts(io: std.Io, stage: std.Io.Dir, allocator: std.mem.Allocator, namespace: []const u8, methods: []const MethodInfo) !void {
    const path = try std.fmt.allocPrint(allocator, "src/{s}/methods.d.ts", .{namespace});
    defer allocator.free(path);

    const file = try stage.createFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    const ns_pascal = try toPascalCase(allocator, namespace);
    defer allocator.free(ns_pascal);

    for (methods) |m| {
        try writer.print("import * as {s} from './{s}/{s}.js'\n", .{ m.name, m.method_part, m.name });
    }

    try writer.print("\n/** Method name enum - provides string literals for each method */\nexport declare const {s}Method: {{\n", .{ns_pascal});
    for (methods) |m| {
        try writer.print("  readonly {s}: '{s}'\n", .{ m.name, m.name });
    }
    try writer.print("}}\n\nexport type {s}Method = keyof {s}Schema\n\n", .{ ns_pascal, ns_pascal });

    try writer.print("/** Maps each {s} method name to its positional params and its result */\nexport interface {s}Schema {{\n", .{ namespace, ns_pascal });
    for (methods) |m| {
        try writer.print("  {s}: {{ params: {s}.Params; result: {s}.Result }}\n", .{ m.name, m.name, m.name });
    }
    try writer.writeAll("}\n\n");

    try writer.print("export type {s}Params<M extends {s}Method> = {s}Schema[M]['params']\n", .{ ns_pascal, ns_pascal, ns_pascal });
    try writer.print("export type {s}Result<M extends {s}Method> = {s}Schema[M]['result']\n\n", .{ ns_pascal, ns_pascal, ns_pascal });

    try writer.writeAll("export {\n");
    for (methods) |m| {
        try writer.print("  {s},\n", .{m.name});
    }
    try writer.writeAll("}\n");

    try writer.flush();
    std.debug.print("Generated {s}\n", .{path});
}

fn generateNamespaceMethodsZig(io: std.Io, stage: std.Io.Dir, allocator: std.mem.Allocator, namespace: []const u8, methods: []const MethodInfo) !void {
    const path = try std.fmt.allocPrint(allocator, "src/{s}/methods.zig", .{namespace});
    defer allocator.free(path);

    const file = try stage.createFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    const ns_pascal = try toPascalCase(allocator, namespace);
    defer allocator.free(ns_pascal);

    try writer.writeAll("const std = @import(\"std\");\n\n");

    // Generate imports
    try writer.print("// Import all {s} method modules\n", .{namespace});
    for (methods) |m| {
        try writer.print("const {s} = @import(\"{s}/{s}.zig\");\n", .{ m.name, m.method_part, m.name });
    }
    try writer.writeAll("\n");

    // Public method modules live in their own scope, separate from the union.
    try writer.writeAll("pub const Methods = struct {\n");
    for (methods) |m| {
        const alias = try toPascalCase(allocator, m.method_part);
        defer allocator.free(alias);
        try writer.print("    pub const {s} = {s};\n", .{ alias, m.name });
    }
    try writer.writeAll("};\n\n");

    // Generate tagged union
    try writer.print(
        \\/// Tagged union of all {s} namespace methods
        \\/// Maps method names to their corresponding parameter and result types
        \\pub const {s}Method = union(enum) {{
        \\
    , .{ namespace, ns_pascal });

    for (methods) |m| {
        try writer.print(
            \\    {s}: struct {{
            \\        params: {s}.Params,
            \\        result: {s}.Result,
            \\    }},
            \\
        , .{ m.name, m.name, m.name });
    }

    try writer.print(
        \\
        \\    /// Get the method name string from the union tag
        \\    pub fn methodName(self: {s}Method) []const u8 {{
        \\        return switch (self) {{
        \\
    , .{ns_pascal});

    for (methods) |m| {
        try writer.print("            .{s} => {s}.method,\n", .{ m.name, m.name });
    }

    try writer.print(
        \\        }};
        \\    }}
        \\
        \\    /// Parse method name string to enum tag
        \\    pub fn fromMethodName(method_name: []const u8) !std.meta.Tag({s}Method) {{
        \\        const map = std.StaticStringMap(std.meta.Tag({s}Method)).initComptime(.{{
        \\
    , .{ ns_pascal, ns_pascal });

    for (methods) |m| {
        try writer.print("            .{{ \"{s}\", .{s} }},\n", .{ m.name, m.name });
    }

    try writer.writeAll(
        \\        });
        \\
        \\        return map.get(method_name) orelse error.UnknownMethod;
        \\    }
        \\};
        \\
    );

    try writer.flush();
    std.debug.print("Generated {s}\n", .{path});
}

fn generateRootJsonRpcJS(io: std.Io, stage: std.Io.Dir, allocator: std.mem.Allocator, namespaces: []const []const u8) !void {
    const path = "src/JsonRpc.js";
    const file = try stage.createFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    try writer.writeAll(
        \\/**
        \\ * Ethereum JSON-RPC Type System
        \\ *
        \\ * This module provides the root JSON-RPC namespace that combines all method namespaces.
        \\ * Imports are kept tree-shakable - only import what you use.
        \\ */
        \\
        \\
    );

    // Re-export namespace methods
    for (namespaces) |ns| {
        try writer.print("export * from './{s}/methods.js'\n", .{ns});
    }

    try writer.writeAll("\n// Export primitive types separately\nexport * as types from './types/index.js'\n\n");

    // Generate JSDoc typedefs for type imports
    try writer.writeAll("/**\n");
    for (namespaces) |ns| {
        const ns_pascal = try toPascalCase(allocator, ns);
        defer allocator.free(ns_pascal);
        try writer.print(" * @typedef {{import('./{s}/methods.js').{s}Method}} {s}Method\n", .{ ns, ns_pascal, ns_pascal });
    }
    try writer.writeAll(" */\n\n");

    // Generate union type for all methods as JSDoc typedef
    try writer.writeAll("/**\n");
    try writer.writeAll(" * Union of all JSON-RPC method names\n");
    try writer.writeAll(" *\n");
    try writer.writeAll(" * @typedef {");
    for (namespaces, 0..) |ns, i| {
        const ns_pascal = try toPascalCase(allocator, ns);
        defer allocator.free(ns_pascal);
        try writer.print("{s}Method", .{ns_pascal});
        if (i < namespaces.len - 1) try writer.writeAll(" | ") else try writer.writeAll("} JsonRpcMethod\n");
    }
    try writer.writeAll(" */\n\n");

    // Generic types such as JsonRpcParams live in JsonRpc.d.ts - JSDoc doesn't support them well
    try writer.writeAll("export {}\n");

    try writer.flush();
    std.debug.print("Generated {s}\n", .{path});
}

fn generateRootJsonRpcDts(io: std.Io, stage: std.Io.Dir, allocator: std.mem.Allocator, namespaces: []const []const u8) !void {
    const path = "src/JsonRpc.d.ts";
    const file = try stage.createFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    for (namespaces) |ns| {
        const ns_pascal = try toPascalCase(allocator, ns);
        defer allocator.free(ns_pascal);
        try writer.print("import type {{ {s}Schema }} from './{s}/methods.js'\n", .{ ns_pascal, ns });
    }
    try writer.writeAll("\n");

    for (namespaces) |ns| {
        try writer.print("export * from './{s}/methods.js'\n", .{ns});
    }
    try writer.writeAll(
        \\
        \\// Export primitive types separately
        \\export * as types from './types/index.js'
        \\export type { Address, BlockSpec, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from './types/index.js'
        \\
        \\/** Maps every JSON-RPC method name to its positional params and its result */
        \\export interface JsonRpcSchema extends
    );
    for (namespaces, 0..) |ns, i| {
        const ns_pascal = try toPascalCase(allocator, ns);
        defer allocator.free(ns_pascal);
        try writer.writeAll(if (i == 0) " " else ", ");
        try writer.print("{s}Schema", .{ns_pascal});
    }
    try writer.writeAll(
        \\ {}
        \\
        \\/** Union of all JSON-RPC method names */
        \\export type JsonRpcMethod = keyof JsonRpcSchema
        \\
        \\/** Positional params of a JSON-RPC method */
        \\export type JsonRpcParams<M extends JsonRpcMethod> = JsonRpcSchema[M]['params']
        \\
        \\/** Result of a JSON-RPC method */
        \\export type JsonRpcResult<M extends JsonRpcMethod> = JsonRpcSchema[M]['result']
        \\
        \\/** Method and params of a request. `params` may be omitted when the method requires none. */
        \\export type JsonRpcRequest<M extends JsonRpcMethod> = {
        \\  [K in M]: { method: K } & ([] extends JsonRpcParams<K>
        \\    ? { params?: JsonRpcParams<K> }
        \\    : { params: JsonRpcParams<K> })
        \\}[M]
        \\
        \\/** EIP-1193 style request function whose params and result follow from the method name */
        \\export type JsonRpcRequestFn = <M extends JsonRpcMethod>(request: { method: M } & JsonRpcRequest<M>) => Promise<JsonRpcResult<M>>
        \\
    );

    try writer.flush();
    std.debug.print("Generated {s}\n", .{path});
}

fn generateRootJsonRpcZig(io: std.Io, stage: std.Io.Dir, allocator: std.mem.Allocator, namespaces: []const []const u8) !void {
    const path = "src/JsonRpc.zig";
    const file = try stage.createFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    try writer.writeAll("const std = @import(\"std\");\n\n");

    // Import namespace methods
    for (namespaces) |ns| {
        const ns_pascal = try toPascalCase(allocator, ns);
        defer allocator.free(ns_pascal);
        try writer.print("const {s}Methods = @import(\"{s}/methods.zig\");\n", .{ ns, ns });
    }

    try writer.writeAll("\n// Export primitive types separately\npub const types = @import(\"types.zig\");\n\n");

    // Generate root tagged union
    try writer.writeAll(
        \\/// Root JSON-RPC method union combining all namespaces
        \\pub const JsonRpcMethod = union(enum) {
        \\
    );

    for (namespaces) |ns| {
        const ns_pascal = try toPascalCase(allocator, ns);
        defer allocator.free(ns_pascal);
        try writer.print("    {s}: {s}Methods.{s}Method,\n", .{ ns, ns, ns_pascal });
    }

    try writer.writeAll(
        \\
        \\    /// Get the full method name string
        \\    pub fn methodName(self: JsonRpcMethod) []const u8 {
        \\        return switch (self) {
        \\
    );

    for (namespaces) |ns| {
        try writer.print("            .{s} => |m| m.methodName(),\n", .{ns});
    }

    try writer.writeAll(
        \\        };
        \\    }
        \\};
        \\
    );

    try writer.flush();
    std.debug.print("Generated {s}\n", .{path});
}

fn generateGoStruct(io: std.Io, allocator: std.mem.Allocator, method: std.json.Value, _: []const u8, method_name: []const u8, file: std.Io.File) !void {
    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    // Determine package name from method name (first part before underscore)
    var parts = std.mem.splitScalar(u8, method_name, '_');
    const package_name = parts.next() orelse "jsonrpc";

    // Write package declaration
    try writer.print("package {s}\n\n", .{package_name});

    try writer.writeAll("import \"github.com/evmts/json-rpc/src/types\"\n\n");

    // Write summary as comment
    if (method.object.get("summary")) |summary| {
        if (summary == .string) {
            try writer.writeAll("// ");
            try typescript.writeCommentText(writer, summary.string);
            try writer.writeAll("\n");
        }
    }

    try writer.writeAll("//\n// Implements the ");
    try writer.writeAll(method_name);
    try writer.writeAll(" JSON-RPC method.\n");

    // Export method name constant
    try writer.writeAll("\n// Method is the JSON-RPC method name\n");
    try writer.writeAll("const Method = \"");
    try writer.writeAll(method_name);
    try writer.writeAll("\"\n\n");

    // Generate Params struct
    if (method.object.get("params")) |params| {
        if (params == .array) {
            try generateGoParams(allocator, params.array, method_name, writer);
        }
    }

    // Generate Result struct
    if (method.object.get("result")) |result| {
        try generateGoResult(allocator, result, method_name, writer);
    }

    try writer.flush();
}

fn generateGoParams(allocator: std.mem.Allocator, params: std.json.Array, method_name: []const u8, writer: anytype) !void {
    const min = wire.minArity(params.items);
    try writer.print("// Params represents the parameters for {s}\ntype Params struct {{\n", .{method_name});
    for (params.items, 0..) |param, i| {
        const schema = param.object.get("schema").?;
        if (schema.object.get("title")) |title| {
            try writer.writeAll("\t// ");
            try typescript.writeCommentText(writer, title.string);
            try writer.writeAll("\n");
        }
        const name = try toPascalCase(allocator, param.object.get("name").?.string);
        defer allocator.free(name);
        try writer.print("\t{s} ", .{name});
        if (i >= min and !wire.isBlockSpec(schema)) try writer.writeAll("*");
        try wire.writeType(writer, schema, .go);
        try writer.writeAll(" `json:\"-\"`\n");
    }
    try writer.writeAll("}\n\nfunc (p Params) MarshalJSON() ([]byte, error) {\n");
    try writer.print("\treturn types.MarshalParams({d}", .{min});
    for (params.items) |param| {
        const name = try toPascalCase(allocator, param.object.get("name").?.string);
        defer allocator.free(name);
        try writer.print(", p.{s}", .{name});
    }
    try writer.writeAll(")\n}\n\nfunc (p *Params) UnmarshalJSON(data []byte) error {\n\tvar next Params\n");
    try writer.print("\tif err := types.UnmarshalParams(data, {d}", .{min});
    for (params.items) |param| {
        const name = try toPascalCase(allocator, param.object.get("name").?.string);
        defer allocator.free(name);
        try writer.print(", &next.{s}", .{name});
    }
    try writer.writeAll("); err != nil {\n\t\treturn err\n\t}\n\t*p = next\n\treturn nil\n}\n\n");
}

fn generateGoResult(_: std.mem.Allocator, result: std.json.Value, method_name: []const u8, writer: anytype) !void {
    const schema = result.object.get("schema").?;
    const nullable = wire.nullable(schema);
    try writer.print("// Result represents the result for {s}\ntype Result struct {{\n\tValue ", .{method_name});
    try wire.writeType(writer, schema, .go);
    try writer.writeAll(" `json:\"-\"`\n}\n\n");
    try writer.writeAll("func (r Result) MarshalJSON() ([]byte, error) {\n");
    try writer.print("\treturn types.MarshalValue(r.Value, {})\n}}\n\n", .{nullable});
    try writer.writeAll("func (r *Result) UnmarshalJSON(data []byte) error {\n\tvar next Result\n");
    try writer.print("\tif err := types.UnmarshalValue(data, &next.Value, {}); err != nil {{\n", .{nullable});
    try writer.writeAll("\t\treturn err\n\t}\n\t*r = next\n\treturn nil\n}\n");
}

fn generateNamespaceMethodsGo(io: std.Io, stage: std.Io.Dir, allocator: std.mem.Allocator, namespace: []const u8, methods: []const MethodInfo) !void {
    const path = try std.fmt.allocPrint(allocator, "src/{s}/methods.go", .{namespace});
    defer allocator.free(path);

    const file = try stage.createFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    const ns_pascal = try toPascalCase(allocator, namespace);
    defer allocator.free(ns_pascal);

    // Write package declaration
    try writer.print("package {s}\n\n", .{namespace});

    // Write file comment
    try writer.print(
        \\// Package {s} provides {s} JSON-RPC methods.
        \\//
        \\// This file provides a type-safe mapping of {s} namespace methods.
        \\
        \\
    , .{ namespace, ns_pascal, namespace });

    // Generate method name constants
    try writer.writeAll("// Method name constants\n");
    try writer.writeAll("const (\n");

    for (methods) |m| {
        const const_name = try toPascalCase(allocator, m.name);
        defer allocator.free(const_name);

        try writer.print("\tMethod{s} = \"{s}\"\n", .{ const_name, m.name });
    }

    try writer.writeAll(")\n\n");

    // Generate method registry
    try writer.writeAll("// MethodRegistry maps method names to their string identifiers\n");
    try writer.print("var MethodRegistry = map[string]string{{\n", .{});

    for (methods) |m| {
        const const_name = try toPascalCase(allocator, m.name);
        defer allocator.free(const_name);

        try writer.print("\t\"{s}\": Method{s},\n", .{ m.name, const_name });
    }

    try writer.writeAll("}\n");

    try writer.flush();
    std.debug.print("Generated {s}\n", .{path});
}

fn generateRootJsonRpcGo(io: std.Io, stage: std.Io.Dir, namespaces: []const []const u8) !void {
    const path = "src/jsonrpc.go";
    const file = try stage.createFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &buffer);
    const writer = &file_writer.interface;

    try writer.writeAll(
        \\// Package jsonrpc provides Ethereum JSON-RPC type definitions.
        \\//
        \\// This package combines all namespace methods into a unified interface.
        \\// Methods are organized by namespace for tree-shakability - import only
        \\// the namespaces you need.
        \\package jsonrpc
        \\
        \\
    );

    // Document available namespaces
    try writer.writeAll("// Available namespaces:\n");
    for (namespaces) |ns| {
        try writer.print("//   - {s}: import \"github.com/evmts/json-rpc/src/{s}\"\n", .{ ns, ns });
    }
    try writer.writeAll("//\n");
    try writer.writeAll("// Primitive types are available at:\n");
    try writer.writeAll("//   - types: import \"github.com/evmts/json-rpc/src/types\"\n");

    try writer.flush();
    std.debug.print("Generated {s}\n", .{path});
}

test "parameter names become valid identifiers" {
    const allocator = std.testing.allocator;
    const cases = [_]struct { name: []const u8, snake: []const u8, pascal: []const u8 }{
        .{ .name = "2nd param", .snake = "_2nd_param", .pascal = "Param2ndParam" },
        .{ .name = "---", .snake = "param", .pascal = "Param" },
        .{ .name = "return", .snake = "_return", .pascal = "Return" },
        .{ .name = "Address", .snake = "address", .pascal = "Address" },
        .{ .name = "blockCount", .snake = "blockcount", .pascal = "BlockCount" },
        .{ .name = "block_hash", .snake = "block_hash", .pascal = "BlockHash" },
        .{ .name = "Block hash", .snake = "block_hash", .pascal = "BlockHash" },
        .{ .name = "Root of the parent beacon block", .snake = "root_of_the_parent_beacon_block", .pascal = "RootOfTheParentBeaconBlock" },
        .{ .name = " fee - recipient ", .snake = "fee_recipient", .pascal = "FeeRecipient" },
    };

    for (cases) |case| {
        const snake = try toSnakeCase(allocator, case.name);
        defer allocator.free(snake);
        try std.testing.expectEqualStrings(case.snake, snake);

        const pascal = try toPascalCase(allocator, case.name);
        defer allocator.free(pascal);
        try std.testing.expectEqualStrings(case.pascal, pascal);
    }
}

test "reject malformed documents and normalized collisions before emission" {
    const cases = [_]struct { input: []const u8, err: anyerror }{
        .{ .input = "[]", .err = error.InvalidDocument },
        .{ .input = "{}", .err = error.NoMethodsFound },
        .{ .input = "{\"methods\":{}}", .err = error.InvalidMethods },
        .{ .input = "{\"methods\":[{}]}", .err = error.MissingMethodName },
        .{ .input = "{\"methods\":[{\"name\":\"eth_1\",\"params\":[],\"result\":{\"schema\":{}}},{\"name\":\"eth_param1\",\"params\":[],\"result\":{\"schema\":{}}}]}", .err = error.DuplicateMethod },
        .{ .input = "{\"methods\":[{\"name\":1}]}", .err = error.InvalidMethodName },
        .{ .input = "{\"methods\":[{\"name\":\"eth_test\",\"params\":null}]}", .err = error.InvalidParams },
        .{ .input = "{\"methods\":[{\"name\":\"eth_test\",\"params\":[{\"name\":\"a\"}]}]}", .err = error.MissingSchema },
        .{ .input = "{\"methods\":[{\"name\":\"eth_test\",\"params\":[{\"name\":\"a\",\"schema\":{\"title\":9}}]}]}", .err = error.InvalidSchema },
        .{ .input = "{\"methods\":[{\"name\":\"eth_test\",\"params\":[],\"result\":null}]}", .err = error.InvalidResult },
        .{ .input = "{\"methods\":[{\"name\":\"eth_test\",\"params\":[{\"name\":\"a b\",\"schema\":{}},{\"name\":\"a-b\",\"schema\":{}}]}]}", .err = error.DuplicateParameter },
    };
    for (cases) |case| {
        const parsed = try std.json.parseFromSlice(Value, std.testing.allocator, case.input, .{});
        defer parsed.deinit();
        try std.testing.expectError(case.err, validateDocument(std.testing.allocator, parsed.value));
    }
}

test "regeneration replaces obsolete methods and rejects malformed input without touching live files" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;
    const allocator = std.testing.allocator;
    try tmp.dir.createDirPath(io, "src/types");
    const a =
        \\{"methods":[{"name":"debug_old","params":[],"result":{"schema":{"type":"boolean"}}},
        \\{"name":"eth_old","params":[],"result":{"schema":{"type":"boolean"}}},
        \\{"name":"eth_keep","params":[],"result":{"schema":{"type":"boolean"}}}]}
    ;
    const b =
        \\{"methods":[{"name":"eth_keep","params":[],"result":{"schema":{"type":"boolean"}}}]}
    ;
    const parsed_a = try std.json.parseFromSlice(Value, allocator, a, .{});
    defer parsed_a.deinit();
    const parsed_b = try std.json.parseFromSlice(Value, allocator, b, .{});
    defer parsed_b.deinit();
    try generate(io, allocator, tmp.dir, parsed_a.value);
    try std.testing.expectError(error.InvalidDocument, generate(io, allocator, tmp.dir, .null));

    // A directory at a file path fails after earlier writers have closed.
    const failed = try outputs.begin(io, tmp.dir);
    try failed.createDirPath(io, "src/eth/keep/eth_keep.go");
    var preserve = false;
    const attempt = emitAndInstall(io, allocator, tmp.dir, failed, parsed_b.value.object.get("methods").?.array, &preserve);
    try outputs.finish(io, tmp.dir, failed, preserve);
    if (attempt) |_| {
        return error.ExpectedWriteFailure;
    } else |_| {}

    // An incomplete tree must also be rejected before moving any live file.
    const stage = try outputs.begin(io, tmp.dir);
    try stage.createDirPath(io, "src/eth/keep");
    var keep = false;
    try std.testing.expectError(error.IncompleteGeneration, outputs.install(io, tmp.dir, stage, &keep));
    try outputs.finish(io, tmp.dir, stage, keep);
    const previous = try tmp.dir.readFileAlloc(io, "src/eth/methods.js", allocator, .limited(65536));
    defer allocator.free(previous);
    try std.testing.expect(std.mem.indexOf(u8, previous, "eth_old") != null);
    const old = try tmp.dir.openDir(io, "src/eth/old", .{});
    old.close(io);
    try generate(io, allocator, tmp.dir, parsed_b.value);
    try std.testing.expectError(error.FileNotFound, tmp.dir.openDir(io, "src/eth/old", .{}));
    try std.testing.expectError(error.FileNotFound, tmp.dir.openDir(io, "src/debug/old", .{}));
    const types_dir = try tmp.dir.openDir(io, "src/types", .{});
    types_dir.close(io);

    var fresh = std.testing.tmpDir(.{});
    defer fresh.cleanup();
    try fresh.dir.createDirPath(io, "src");
    try generate(io, allocator, fresh.dir, parsed_b.value);
    for ([_][]const u8{ "src/eth/methods.js", "src/eth/keep/eth_keep.zig", "src/JsonRpc.d.ts", "src/debug/methods.zig", "src/engine/methods.zig" }) |path| {
        const expected = try fresh.dir.readFileAlloc(io, path, allocator, .limited(65536));
        defer allocator.free(expected);
        const actual = try tmp.dir.readFileAlloc(io, path, allocator, .limited(65536));
        defer allocator.free(actual);
        try std.testing.expectEqualStrings(expected, actual);
    }
}
