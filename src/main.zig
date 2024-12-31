const std = @import("std");

const stdout = std.io.getStdOut().writer();
const Command = enum { echo, exit, type, };

// TODO: Turn this into Enum
const builtin_commands = [_][]const u8 {"echo", "exit", "type", "pwd", "cd"};

pub fn main() !void {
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
      try handleEcho(args);
    } else if (std.mem.eql(u8, command, "type")) {
      try handleType(args);
    } else if (std.mem.eql(u8, command, "pwd")) {
      try handlePwd();
    } else if (std.mem.eql(u8, command, "cd")) { 
      try handleCd(args);      
    } else if (try isExecuteable(command)) {
      var cmd = std.ArrayList([]const u8).init(std.heap.page_allocator);
      defer cmd.deinit();

      try cmd.append(command);
      
      while (inputs.next()) |arg| {
        try cmd.append(arg);
      }

      var child = std.process.Child.init(cmd.items, std.heap.page_allocator);
      _ = try child.spawnAndWait();
    } else {
      try stdout.print("{s}: command not found\n", .{command});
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
  return try stdout.print("{s}\n", .{args});
}

fn handleType(args: []const u8) !void {
  for (builtin_commands) |command| {
    if (std.mem.eql(u8, command, args)) {
      try stdout.print("{s} is a shell builtin\n", .{args});
      return;
    }
  }
  
  var gpa = std.heap.GeneralPurposeAllocator(.{}){};
  const alloc = gpa.allocator();
  
  const path = try findPath(alloc, args);
  if (path) |p| {
    try stdout.print("{s} is {s}\n", .{args, p}); 
  } else {
    try stdout.print("{s}: not found\n", .{args});
  }
}

fn handlePwd() !void {
  const path = try std.fs.cwd().realpathAlloc(std.heap.page_allocator, ".");
  try stdout.print("{s}\n", .{path});
}

fn handleCd(arg: []const u8) !void {
  const path = if (std.mem.eql(u8, arg, "~")) 
    std.posix.getenv("HOME") orelse unreachable
  else
    arg;
  
  var dir = std.fs.cwd().openDir(path, .{}) catch {
    try stdout.print("cd: {s}: No such file or directory\n", .{path});
    return;
  };
  defer dir.close();

  try dir.setAsCwd();
}

fn findPath(alloc: std.mem.Allocator, name: []const u8) !?[]const u8 {
  const path = std.posix.getenv("PATH") orelse "";
  var iter = std.mem.tokenizeScalar(u8, path, ':');

  while (iter.next()) |dir| {
    const full_path = try std.fs.path.join(alloc, &[_][]const u8{dir, name});

    if (std.fs.cwd().access(full_path, std.fs.File.OpenFlags{})) {
      return full_path;
    } else |_| {}

    defer alloc.free(full_path);
  }
  return null; 
}

fn isExecuteable(args: []const u8) !bool {
  const path = try findPath(std.heap.page_allocator, args);
  if (path) |p| {
    if (p.len != 0) {
      return true;
    } 
  }
  return false;
}
