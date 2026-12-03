const std = @import("std");

pub fn cd(io: std.Io, path: []const u8) !void {
    std.Io.Dir.openDirAbsolute(io, path, .{ .access_sub_paths = true, .follow_symlinks = true });
}
