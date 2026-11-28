// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:native_toolchain_ninja/src/ninja/ninja_build_runner.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  test(
    '_parseDependencies parses dependency entries from ninja deps output',
    () async {
      final fixture = await File.fromUri(
        packageUri.resolve('test/ninja/testfiles/deps1'),
      ).readAsString();
      final runner = NinjaBuildRunner(
        buildFile: packageUri.resolve('test/ninja/testfiles/build.ninja'),
        ninjaExecutable: packageUri.resolve('test/ninja/testfiles/ninja'),
        packageRoot: packageUri,
        logger: null,
      );

      expect(
        runner.parseDependenciesForTesting(fixture),
        unorderedEquals([
          Uri.file('/Users/Matej/Projects/flutter/custom_window/src/macos.m'),
          Uri.file('/Users/Matej/Projects/flutter/custom_window/src/macos.h'),
        ]),
      );
    },
  );

  group('compile_commands.json local package detection', () {
    NinjaBuildRunner runnerFor({
      required Uri buildFile,
      required Uri packageRoot,
    }) => NinjaBuildRunner(
      buildFile: buildFile,
      ninjaExecutable: Uri.file('/usr/bin/ninja'),
      packageRoot: packageRoot,
      logger: null,
    );

    test('true for standalone package build inside packageRoot', () {
      final runner = runnerFor(
        buildFile: Uri.file(
          '/workspace/my_pkg/.dart_tool/hooks_runner/shared/my_pkg/build/abc/build.ninja',
        ),
        packageRoot: Uri.directory('/workspace/my_pkg'),
      );
      expect(runner.shouldWriteCompileCommandsForTesting, isTrue);
    });

    test('true for pub workspace member package', () {
      final runner = runnerFor(
        buildFile: Uri.file(
          '/workspace/.dart_tool/hooks_runner/shared/my_pkg/build/abc/build.ninja',
        ),
        packageRoot: Uri.directory('/workspace/packages/my_pkg'),
      );
      expect(runner.shouldWriteCompileCommandsForTesting, isTrue);
    });

    test('false for external pub-cache package', () {
      final runner = runnerFor(
        buildFile: Uri.file(
          '/workspace/.dart_tool/hooks_runner/shared/other/build/abc/build.ninja',
        ),
        packageRoot: Uri.directory(
          '/Users/dev/.pub-cache/hosted/pub.dev/other-1.0.0',
        ),
      );
      expect(runner.shouldWriteCompileCommandsForTesting, isFalse);
    });

    test('false for unrelated build directory without .dart_tool', () {
      final runner = runnerFor(
        buildFile: Uri.file('/tmp/out/build.ninja'),
        packageRoot: Uri.directory('/workspace/packages/my_pkg'),
      );
      expect(runner.shouldWriteCompileCommandsForTesting, isFalse);
    });
  });
}
