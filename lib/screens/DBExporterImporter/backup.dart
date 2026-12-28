import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:tappitas/models/tapa.dart';

/// Removes every tappa from the open database.
Future<void> clearTapas() async {
  final isar = Isar.getInstance()!;
  await isar.writeTxn(() => isar.tapas.clear());
}

/// Writes a copy of the open database to [tempPath] and returns it.
Future<File> exportDatabase(String tempPath) async {
  final file = File('$tempPath/export.isar');
  if (await file.exists()) await file.delete();
  await Isar.getInstance()!.copyToFile(file.path);
  return file;
}

/// Replaces the contents of the open database with those of [backup].
///
/// The backup is opened and read completely first, so an invalid file throws
/// and leaves the current collection untouched.
Future<void> importDatabase(File backup, String directory) async {
  const name = 'import_check';
  final copy = await backup.copy('$directory/$name.isar');

  final List<Tapa> tapas;
  try {
    final source =
        await Isar.open([TapaSchema], directory: directory, name: name);
    try {
      tapas = await source.tapas.where().findAll();
    } finally {
      await source.close();
    }
  } finally {
    for (final path in [copy.path, '${copy.path}.lock']) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  final isar = Isar.getInstance()!;
  await isar.writeTxn(() async {
    await isar.tapas.clear();
    await isar.tapas.putAll(tapas);
  });
}
