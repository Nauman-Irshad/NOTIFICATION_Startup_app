import 'dart:io';
import 'dart:async';

class PlatformProcess {
  static Future<PlatformProcessResult> run(String executable, List<String> arguments) async {
    final result = await Process.run(executable, arguments);
    return PlatformProcessResult(result.stdout, result.stderr, result.exitCode);
  }
}

class PlatformProcessResult {
  final dynamic stdout;
  final dynamic stderr;
  final int exitCode;

  PlatformProcessResult(this.stdout, this.stderr, this.exitCode);
}
