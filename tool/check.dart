import 'dart:io';

/// Run from IntelliJ via EpicStream Checks or use `fvm dart tool/check.dart`.
Future<void> main() async {
  final root = Platform.script.resolve('../');
  final bin = root.resolve('.fvm/flutter_sdk/bin/');
  final suffix = Platform.isWindows ? '.bat' : '';
  const checks = [
    ['flutter', 'pub', 'get', '--enforce-lockfile'],
    ['flutter', 'gen-l10n'],
    [
      'dart',
      'format',
      '--output=none',
      '--set-exit-if-changed',
      'lib',
      'test',
      'tool',
    ],
    ['flutter', 'analyze', '--no-pub', '--fatal-infos', '--fatal-warnings'],
    ['flutter', 'test', '--no-pub', '--coverage'],
    ['dart', 'tool/check_coverage.dart'],
  ];

  for (final (index, command) in checks.indexed) {
    final executable = File.fromUri(bin.resolve('${command.first}$suffix'));
    if (!executable.existsSync()) {
      stderr.writeln('Missing project SDK tool: ${executable.path}');
      stderr.writeln('Run "fvm install" in the project folder and try again.');
      exitCode = 1;
      return;
    }

    stdout.writeln('\n[${index + 1}/${checks.length}] ${command.join(' ')}');
    try {
      final process = await Process.start(
        executable.path,
        command.sublist(1),
        workingDirectory: root.toFilePath(),
        runInShell: Platform.isWindows,
        mode: ProcessStartMode.inheritStdio,
      );
      final result = await process.exitCode;
      if (result != 0) {
        stderr.writeln('\nStopped at ${command.take(2).join(' ')}.');
        if (command[1] == 'format') {
          stderr.writeln('To format, run "fvm dart format lib test tool".');
        }
        exitCode = result;
        return;
      }
    } on ProcessException catch (error) {
      stderr.writeln('Could not start ${command.first}. $error');
      exitCode = 1;
      return;
    }
  }

  stdout.writeln('\nAll EpicStream checks passed.');
}
