const std = @import("std");
const Io = std.Io;
const Config = @import("config.zig").Config;
const Ls = @import("ls.zig");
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

        if (input == null) {
            continue;
        } else if (std.mem.startsWith(u8, input.?, "ls")) {
            try stdout.print("{s}\n", .{try Ls.ls(init.io, init.gpa, null, "la")});
        } else {
            try stdout.print("{s}", .{"here\n"});
        }
    }
}
