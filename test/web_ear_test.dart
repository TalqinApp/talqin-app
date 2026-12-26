// The web build's ear (web/ear/worker.js) is the TypeScript tracker as it is now: built again here and compared (an
// older one in the repo follows readers by older rules on the web only). Skipped without the tracker's node_modules.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const tracker = '../talqin-api/packages/tracker';
  final esbuild = File('$tracker/node_modules/esbuild/bin/esbuild');
  test('web/ear/worker.js is built from the tracker as it is', () async {
    final out = Directory.systemTemp.createTempSync('talqin_ear');
    addTearDown(() => out.deleteSync(recursive: true));
    final r = await Process.run('node', [
      esbuild.path, 'web_ear/worker.ts', '--bundle', '--format=iife', '--target=es2020', '--minify',
      '--alias:@talqin/tracker=$tracker/src/index.ts', '--log-level=warning', '--outfile=${out.path}/worker.js',
    ]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    expect(File('${out.path}/worker.js').readAsStringSync(), File('web/ear/worker.js').readAsStringSync(),
        reason: 'run: bash tool/build_web_ear.sh');
  }, skip: esbuild.existsSync() ? false : 'no $tracker/node_modules');
}
