import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:localsend_app/flow/receive/windows_process.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:win32/win32.dart';

final _logger = Logger('FlowActionOpen');

/// Opens [path] and passes [files] as arguments.
///
/// A console program is started with `CREATE_NEW_CONSOLE` and its own folder as
/// the working directory. `Process.start` in detached mode points standard input
/// at NUL, so a tool that reads a key never waits and falls through to its
/// "press any key" exit. A GUI program and any other file go through the shell,
/// which opens a document in its usual app and still starts a console program
/// with a real console.
bool openWindowsFlowAction(String path, List<String> files) {
  if (!File(path).existsSync()) {
    return false;
  }
  final directory = p.dirname(path);
  final extension = p.extension(path).toLowerCase();
  if (extension == '.exe' || extension == '.com') {
    if (fileIsWindowsConsoleProgram(path)) {
      return _startConsole(path, files, directory);
    }
  }
  return _shellExecute(path, files, directory);
}

bool _startConsole(String executable, List<String> arguments, String directory) {
  final application = executable.toNativeUtf16();
  final commandLine = windowsCommandLine(executable, arguments).toNativeUtf16();
  final workingDirectory = directory.toNativeUtf16();
  final startup = calloc<STARTUPINFO>();
  final process = calloc<PROCESS_INFORMATION>();
  try {
    startup.ref.cb = sizeOf<STARTUPINFO>();
    final started = CreateProcess(
      application,
      commandLine,
      nullptr,
      nullptr,
      0,
      CREATE_NEW_CONSOLE | CREATE_NEW_PROCESS_GROUP | CREATE_UNICODE_ENVIRONMENT,
      nullptr,
      workingDirectory,
      startup,
      process,
    );
    if (started == 0) {
      _logger.warning('Starting $executable failed (${GetLastError()})');
      return false;
    }
    CloseHandle(process.ref.hProcess);
    CloseHandle(process.ref.hThread);
    return true;
  } finally {
    calloc.free(application);
    calloc.free(commandLine);
    calloc.free(workingDirectory);
    calloc.free(startup);
    calloc.free(process);
  }
}

bool _shellExecute(String path, List<String> files, String directory) {
  final operation = 'open'.toNativeUtf16();
  final file = path.toNativeUtf16();
  final parameters = files.isEmpty ? nullptr : windowsParameterString(files).toNativeUtf16();
  final workingDirectory = directory.toNativeUtf16();
  try {
    final result = ShellExecute(0, operation, file, parameters, workingDirectory, SW_SHOWNORMAL);
    if (result <= 32) {
      _logger.warning('Opening $path failed ($result)');
      return false;
    }
    return true;
  } finally {
    calloc.free(operation);
    calloc.free(file);
    if (files.isNotEmpty) {
      calloc.free(parameters);
    }
    calloc.free(workingDirectory);
  }
}
