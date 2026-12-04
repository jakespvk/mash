const std = @import("std");
const Io = std.Io;
const Config = @import("config.zig").Config;
const Ls = @import("ls.zig");
const Cd = @import("cd.zig");
const Type = @import("type.zig");
const Context = @import("context.zig");

const mash = @import("mash");

pub fn main(init: std.process.Init) !void {
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer: Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    const default_dir = try std.Io.Dir.openDirAbsolute(init.io, "F:/", .{ .iterate = true, .access_sub_paths = true, .follow_symlinks = true });
    var app_ctx: Context = try .init(init.io, default_dir);

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader: Io.File.Reader = .init(.stdin(), init.io, &stdin_buffer);
    const stdin = &stdin_reader.interface;

    while (true) {
        var dir_path_name_buf: [1024]u8 = undefined;
        const dir_path_name_size = try app_ctx.cwd.realPath(init.io, &dir_path_name_buf);
        try stdout.print("{s} {s}", .{ Config.default_prompt, dir_path_name_buf[0..dir_path_name_size] });
        try stdout.flush();
        const input = try stdin.takeDelimiter('\n');

        var command: Command = undefined;

        if (input == null) {
            continue;
        } else {
            command = try parse_input(input.?);
        }

        if (std.mem.eql(u8, command.command, "ls")) {
            const output = try Ls.ls(init.io, init.gpa, &app_ctx, command.args, command.flags);
            try stdout.writeAll(output);
            try stdout.writeAll("\n");
        }

        if (std.mem.eql(u8, command.command, "cd")) {
            try Cd.cd(init.io, &app_ctx, command.args.?);
        }
    }
}

const Command = struct {
    command: []const u8,
    flags: ?[]const u8,
    args: ?[]const u8,
};

fn parse_input(input: []const u8) !Command {
    var input_iter = std.mem.splitAny(u8, input, " ");
    var command: Command = undefined;
    command.flags = null;
    command.args = null;

    command.command = input_iter.first();

    while (input_iter.next()) |item| {
        if (std.mem.startsWith(u8, item, "-")) {
            command.flags = std.mem.trimStart(u8, item, "-");
        } else {
            command.args = item;
        }
    }

    return command;
}
