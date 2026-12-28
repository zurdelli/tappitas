import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:isar_community/isar.dart';

/// Loads the desktop library of Isar, which `flutter test` does not bundle.
Future<void> initIsarForTests() async {
  final configFile = File('.dart_tool/package_config.json').absolute;
  final config = jsonDecode(await configFile.readAsString());
  final root = (config['packages'] as List).firstWhere(
      (p) => p['name'] == 'isar_community_flutter_libs')['rootUri'];
  final libs = configFile.uri.resolve('$root/');
  await Isar.initializeIsarCore(libraries: {
    Abi.linuxX64: libs.resolve('linux/libisar.so').toFilePath(),
    Abi.macosArm64: libs.resolve('macos/libisar.dylib').toFilePath(),
    Abi.macosX64: libs.resolve('macos/libisar.dylib').toFilePath(),
    Abi.windowsX64: libs.resolve('windows/libisar.dll').toFilePath(),
  });
}
