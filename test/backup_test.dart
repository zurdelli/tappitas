import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:tappitas/models/tapa.dart';
import 'package:tappitas/screens/DBExporterImporter/backup.dart';

void main() {
  late Directory dir;
  late Isar isar;

  setUpAll(() async {
    final configFile = File('.dart_tool/package_config.json').absolute;
    final config = jsonDecode(await configFile.readAsString());
    final root = (config['packages'] as List).firstWhere(
        (p) => p['name'] == 'isar_community_flutter_libs')['rootUri'];
    final libs = configFile.uri.resolve('$root/');
    await Isar.initializeIsarCore(libraries: {
      Abi.linuxX64: libs.resolve('linux/libisar.so').toFilePath(),
      Abi.macosArm64: libs.resolve('macos/libisar.dylib').toFilePath(),
      Abi.macosX64: libs.resolve('macos/libisar.dylib').toFilePath(),
      Abi.windowsX64: libs.resolve('windows/isar.dll').toFilePath(),
    });
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('tappitas_test');
    isar = await Isar.open([TapaSchema], directory: dir.path);
    await isar.writeTxn(() => isar.tapas.put(Tapa(brewery: 'Mine')));
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  test('exports and imports the collection', () async {
    final backup = await exportDatabase(dir.path);
    await clearTapas();
    expect(await isar.tapas.count(), 0);

    await importDatabase(backup, dir.path);
    final tapas = await isar.tapas.where().findAll();
    expect(tapas.single.brewery, 'Mine');
  });

  test('imports a backup made with the original isar 3.1.0', () async {
    await importDatabase(
        File('test/fixtures/backup_isar_3_1_0.isar'), dir.path);
    final tapas = await isar.tapas.where().findAll();
    expect(tapas.length, 20);
    expect(tapas.first.brewery, 'Brewery 1');
    expect(tapas.first.brewCountry, 'España');
    expect(tapas.first.rating, 3.5);
    expect(await isar.tapas.filter().primColorContains('Red').count(), 20);
  });

  test('opens in place a database made with the original isar 3.1.0',
      () async {
    await File('test/fixtures/backup_isar_3_1_0.isar')
        .copy('${dir.path}/old.isar');
    final old =
        await Isar.open([TapaSchema], directory: dir.path, name: 'old');
    expect(await old.tapas.where().sortByBrewery().count(), 20);
    await old.writeTxn(() => old.tapas.put(Tapa(brewery: 'New')));
    expect(await old.tapas.count(), 21);
    await old.close(deleteFromDisk: true);
  });

  test('an invalid file is rejected and keeps the collection', () async {
    final bad = File('${dir.path}/bad.isar');
    await bad.writeAsString('not a database ' * 1000);
    await expectLater(importDatabase(bad, dir.path), throwsA(anything));
    final tapas = await isar.tapas.where().findAll();
    expect(tapas.single.brewery, 'Mine');
  });
}
