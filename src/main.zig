const std = @import("std");

const Command = enum { echo, exit, type, };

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
    const builtin_commands = "echo exit type";

    if (std.mem.eql(u8, command, "exit")) {
      if (args.len != 0) {
        std.process.exit(args[0] - '0');
      }
      else {
        std.process.exit(0);
      }
    } else if (std.mem.eql(u8, command, "echo")) {
      _ = try stdout.write(args);
      _ = try stdout.write("\n");
    } else if(std.mem.eql(u8, command, "type")) {
      if (std.mem.count(u8, builtin_commands, args) == 1) {
        try stdout.print("{s} is a shell builtin\n", .{command});
      } else {
        try stdout.print("{s}: not found\n", .{args});
      }
    } else {
      try stdout.print("{s}: not found\n", .{user_input});
    }
  }
}
