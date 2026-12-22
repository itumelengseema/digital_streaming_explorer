import 'dart:io';

void main(List<String> args) {
  const coveragePath = 'coverage/lcov.info';
  final threshold = args.isEmpty ? 90.0 : double.tryParse(args.first);

  if (threshold == null ||
      !threshold.isFinite ||
      threshold < 90 ||
      threshold > 100) {
    stderr.writeln('Invalid coverage threshold.');
    exitCode = 1;
    return;
  }

  final coverageFile = File(coveragePath);

  if (!coverageFile.existsSync()) {
    stderr.writeln('Coverage report not found: $coveragePath');
    exitCode = 1;
    return;
  }

  var totalLines = 0;
  var coveredLines = 0;

  for (final line in coverageFile.readAsLinesSync()) {
    if (line.startsWith('LF:')) {
      totalLines += int.parse(line.substring(3));
    } else if (line.startsWith('LH:')) {
      coveredLines += int.parse(line.substring(3));
    }
  }

  if (totalLines == 0) {
    stderr.writeln('No executable lines found in coverage report.');
    exitCode = 1;
    return;
  }

  final coverage = (coveredLines / totalLines) * 100;

  stdout.writeln('==============================');
  stdout.writeln('      Code Coverage Report');
  stdout.writeln('==============================');
  stdout.writeln('Total lines: $totalLines');
  stdout.writeln('Covered lines: $coveredLines');
  stdout.writeln('Uncovered lines: ${totalLines - coveredLines}');
  stdout.writeln('Coverage: ${coverage.toStringAsFixed(2)}%');
  stdout.writeln('Required: ${threshold.toStringAsFixed(2)}%');
  stdout.writeln('==============================');

  if (coverage < threshold) {
    stderr.writeln('FAILED: Coverage below required threshold.');
    exitCode = 1;
    return;
  }

  stdout.writeln('PASSED: Coverage requirement satisfied.');
}
