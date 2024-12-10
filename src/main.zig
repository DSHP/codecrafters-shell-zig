const std = @import("std");

const stdout = std.io.getStdOut().writer();
const Command = enum { echo, exit, type, };

const builtin_commands = "echo exit type";

pub fn main() !void {
  // const stdout = std.io.getStdOut().writer();
    
  while (true) {
    try stdout.print("$ ", .{});

    const stdin = std.io.getStdIn().reader();
    var buffer: [1024]u8 = undefined;
    const user_input = try stdin.readUntilDelimiter(&buffer, '\n');

    var inputs = std.mem.splitSequence(u8, user_input, " ");
    const command = inputs.first();
    const args = inputs.rest();

    if (std.mem.eql(u8, command, "exit")) {
      handleExit(args); 
    } else if (std.mem.eql(u8, command, "echo")) {
      // _ = try handleEcho(args);
      try stdout.print("{s}\n", .{args});
    } else if(std.mem.eql(u8, command, "type")) {
      // handleType(args);
      if (std.mem.count(u8, builtin_commands, args) == 1) {
        try stdout.print("{s} is a shell builtin\n", .{args});
      } 
      
      var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
      defer arena.deinit();

      const env_map = try arena.allocator().create(std.process.EnvMap);
      env_map.* = try std.process.getEnvMap(arena.allocator());
      // defer env_map.deinit();

      const path = env_map.get("PATH") orelse undefined;

      if (path.len > 0) {
        try stdout.print("{s} is {s}\n", .{args, path}); 
      } else {
        try stdout.print("{s}: not found\n", .{args});
      }
    } else {
      try stdout.print("{s}: not found\n", .{user_input});
    }
  }
}

fn handleExit(args: []const u8) void {
  if (args.len != 0) {
    std.process.exit(args[0] - '0');
  }
  std.process.exit(0);
}

fn handleEcho(args: []const u8) !void {
  try stdout.print("{s}\n", args);
}

fn handleType(args: []const u8) !void {
  if (std.mem.count(u8, builtin_commands, args) == 1) {
    try stdout.print("{s} is a shell builtin\n", .{args});
    return;
  } 
    
  var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
  defer arena.deinit();

  const env_map = try arena.allocator().create(std.process.EnvMap);
  env_map.* = try std.process.getEnvMap(arena.allocator());
  // defer env_map.deinit();

  const path = env_map.get("PATH") orelse undefined;

  if (path != undefined) {
    try stdout.print("{s} is {s}", .{args, path});  
  } else {
    try stdout.print("{s}: not found\n", .{args});
  }
}
