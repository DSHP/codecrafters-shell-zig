const std = @import("std");

pub fn main() !void {
  // Uncomment this block to pass the first stage
  const stdout = std.io.getStdOut().writer();
    
  while (true) {
    try stdout.print("$ ", .{});

    const stdin = std.io.getStdIn().reader();
    var buffer: [1024]u8 = undefined;
    const user_input = try stdin.readUntilDelimiter(&buffer, '\n');

    var inputs = std.mem.splitSequence(u8, user_input, " ");
    const command = inputs.first();
    const args = inputs.rest();

    if (std.mem.eql(u8, command, "exit")) {
      try std.process.exit(args[0] - '0');
    }
    else if (std.mem.eql(u8, command, "echo")) {
      _ = try stdout.write(args);
      _ = try stdout.write("\n");
    } else {
      try stdout.print("{s}: not found\n", .{user_input});
    }
  }
}
