const std = @import("std");

pub fn main() !void {
    // Uncomment this block to pass the first stage
    const stdout = std.io.getStdOut().writer();
    
    while (true) {
      try stdout.print("$ ", .{});

      const stdin = std.io.getStdIn().reader();
      var buffer: [1024]u8 = undefined;
      const user_input = try stdin.readUntilDelimiter(&buffer, '\n');

      if (std.mem.eql(u8, user_input, "exit")) {
        break;
      }  
      try stdout.print("{s}: not found\n", .{user_input});
    }
}
