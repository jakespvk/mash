const std = @import("std");
const Io = std.Io;
const Config = @import("config.zig").Config;
const Ls = @import("ls.zig");
const Cd = @import("cd.zig");
const Type = @import("type.zig");

const mash = @import("mash");

pub fn main(init: std.process.Init) !void {
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer: Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader: Io.File.Reader = .init(.stdin(), init.io, &stdin_buffer);
    const stdin = &stdin_reader.interface;

    while (true) {
        try stdout.print("{s}", .{Config.default_prompt});
        try stdout.flush();
        const input = try stdin.takeDelimiter('\n');

        var command: Command = undefined;

        if (input == null) {
            continue;
        } else {
            command = try parse_input(input.?);
        }

        if (std.mem.eql(u8, command.command, "ls")) {
            const output = try Ls.ls(init.io, init.gpa, command.args, command.flags);
            try stdout.writeAll(output);
            try stdout.writeAll("\n");
        }

        if (std.mem.eql(u8, command.command, "cd")) {
            try Cd.cd();
        }

        // } else if (std.mem.startsWith(u8, input.?, "ls")) {
        //     try stdout.print("{s}\n", .{try Ls.ls(init.io, init.gpa, null, "la")});
        // } else {
        //     try stdout.print("{s}", .{"here\n"});
        // }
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
