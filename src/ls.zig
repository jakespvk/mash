const std = @import("std");
const Context = @import("context.zig");

pub fn ls(io: std.Io, allocator: std.mem.Allocator, app_ctx: *Context, requested_dir: ?[]const u8, flags: ?[]const u8) ![]const u8 {
    _ = requested_dir;

    var list_view = false;
    var show_all = false;

    if (flags != null) {
        if (std.mem.findScalar(u8, flags.?, 'l') != null) {
            list_view = true;
        }

        if (std.mem.findScalar(u8, flags.?, 'a') != null) {
            show_all = true;
        }
    }

    var output_str = try allocator.alloc(u8, 4096);
    var output_offset: usize = 0;

    const cwd_dir = try std.Io.Dir.openDir(app_ctx.cwd, io, "", .{ .iterate = true });
    defer cwd_dir.close(io);

    var cwd_iter = cwd_dir.iterate();

    while (try cwd_iter.next(io)) |item| {
        if (!show_all and std.mem.startsWith(u8, item.name, ".")) {
            continue;
        }

        for (item.name) |char| {
            output_str[output_offset] = char;
            output_offset += 1;
        }

        if (list_view) {
            output_str[output_offset] = '\n';
            output_offset += 1;
        } else {
            output_str[output_offset] = '\t';
            output_offset += 1;
        }
    }

    return output_str[0..output_offset];
}
