const std = @import("std");
const Context = @import("context.zig");

pub fn cd(io: std.Io, app_ctx: *Context, path: []const u8) !void {
    app_ctx.cwd = std.Io.Dir.openDirAbsolute(io, path, .{ .access_sub_paths = true, .follow_symlinks = true }) catch |err| switch (err) {
        error.FileNotFound => {
            try app_ctx.write_stdout("File not found");
            return;
        },
        else => {
            try app_ctx.write_stdout("some other OpenError");
            return;
        },
    };
}

// pub const OpenError = error{
//     FileNotFound,
//     NotDir,
//     AccessDenied,
//     PermissionDenied,
//     SymLinkLoop,
//     ProcessFdQuotaExceeded,
//     SystemFdQuotaExceeded,
//     NoDevice,
//     SystemResources,
//     /// On Windows, `\\server` or `\\server\share` was not found.
//     NetworkNotFound,
// } || PathNameError || Io.Cancelable || Io.UnexpectedError;
