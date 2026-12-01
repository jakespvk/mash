const std = @import("std");

pub fn mash_type() ![]const u8 {
    std.fs.cwd();
    return "all your files and directories!";
}
