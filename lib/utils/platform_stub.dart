import 'dart:async';

class PlatformProcess {
  static Future<PlatformProcessResult> run(String executable, List<String> arguments) async {
    throw UnsupportedError("Process.run is only supported on native platforms.");
  }
}

class PlatformProcessResult {
  final dynamic stdout;
  final dynamic stderr;
  final int exitCode;

  PlatformProcessResult(this.stdout, this.stderr, this.exitCode);
}
