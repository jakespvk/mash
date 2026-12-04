const std = @import("std");

const Context = @This();

cwd: std.Io.Dir,
stdout_writer: *std.Io.Writer,

pub fn init(io: std.Io, default_dir: std.Io.Dir) !Context {
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer: std.Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    return .{ .cwd = default_dir, .stdout_writer = stdout };
}

pub fn write_stdout(this: *Context, msg: []const u8) !void {
    try this.stdout_writer.writeAll(msg);
}
