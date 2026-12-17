import 'dart:io';
import 'dart:typed_data';

/// Quotes [argument] the way `CommandLineToArgvW` reads a Windows command line.
String quoteWindowsArgument(String argument) {
  if (argument.isNotEmpty && !argument.contains(RegExp(r'[\t\n\v "]'))) {
    return argument;
  }
  final buffer = StringBuffer('"');
  var backslashes = 0;
  for (final unit in argument.codeUnits) {
    if (unit == 0x5c) {
      backslashes++;
      continue;
    }
    if (unit == 0x22) {
      buffer.write(r'\' * (backslashes * 2 + 1));
      buffer.write('"');
      backslashes = 0;
      continue;
    }
    if (backslashes > 0) {
      buffer.write(r'\' * backslashes);
      backslashes = 0;
    }
    buffer.writeCharCode(unit);
  }
  buffer.write(r'\' * (backslashes * 2));
  buffer.write('"');
  return buffer.toString();
}

/// Command line for `CreateProcess`, including the program path as the first token.
String windowsCommandLine(String executable, List<String> arguments) {
  return [executable, ...arguments].map(quoteWindowsArgument).join(' ');
}

/// Arguments only, for `ShellExecute`. Empty when there is nothing to pass.
String windowsParameterString(List<String> arguments) {
  return arguments.map(quoteWindowsArgument).join(' ');
}

/// True for a console PE, false for a GUI PE, null when [bytes] is not a PE header.
bool? windowsPeIsConsole(Uint8List bytes) {
  if (bytes.length < 0x40 || bytes[0] != 0x4d || bytes[1] != 0x5a) {
    return null;
  }
  final dos = ByteData.sublistView(bytes);
  final offset = dos.getUint32(0x3c, Endian.little);
  const optionalHeader = 24;
  const subsystemOffset = 68;
  final subsystemAt = offset + optionalHeader + subsystemOffset;
  if (subsystemAt + 2 > bytes.length || offset + 6 > bytes.length) {
    return null;
  }
  if (bytes[offset] != 0x50 || bytes[offset + 1] != 0x45 || bytes[offset + 2] != 0 || bytes[offset + 3] != 0) {
    return null;
  }
  final pe = ByteData.sublistView(bytes);
  final magic = pe.getUint16(offset + optionalHeader, Endian.little);
  if (magic != 0x10b && magic != 0x20b) {
    return null;
  }
  final subsystem = pe.getUint16(subsystemAt, Endian.little);
  if (subsystem != 2 && subsystem != 3) {
    return null;
  }
  return subsystem == 3;
}

/// True when [path] is a console executable. A GUI program and anything unreadable are false.
bool fileIsWindowsConsoleProgram(String path) {
  RandomAccessFile? file;
  try {
    file = File(path).openSync();
    final length = file.lengthSync();
    if (length < 0x40) {
      return false;
    }
    final dos = file.readSync(0x40);
    if (dos.length < 0x40) {
      return false;
    }
    final offset = ByteData.sublistView(dos).getUint32(0x3c, Endian.little);
    final need = offset + 24 + 70;
    if (need <= 0 || need > length || need > 1024 * 1024) {
      return false;
    }
    file.setPositionSync(0);
    final bytes = file.readSync(need);
    return windowsPeIsConsole(bytes) == true;
  } catch (_) {
    return false;
  } finally {
    file?.closeSync();
  }
}
