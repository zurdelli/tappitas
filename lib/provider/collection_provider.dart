import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:tappitas/data/backup.dart' as backup;
import 'package:tappitas/data/photos.dart';
import 'package:tappitas/db.dart';
import 'package:tappitas/models/tapa.dart';
import 'package:tappitas/provider/settings_provider.dart';

/// The whole collection. Every screen reads it from here.
class CollectionProvider extends ChangeNotifier {
  CollectionProvider(this._settings, {Future<Isar> Function()? open})
      : _open = open ?? openDatabase;

  final SettingsProvider _settings;
  final Future<Isar> Function() _open;
  late Isar _isar;

  List<Tapa> _caps = [];
  List<Tapa> get caps => _caps;

  bool _loading = true;
  bool get loading => _loading;

  bool _failed = false;
  bool get failed => _failed;

  /// Progress of the photo reduction, or null when it is not running.
  ({int done, int total})? _photoProgress;
  ({int done, int total})? get photoProgress => _photoProgress;

  Future<void> load() async {
    try {
      _isar = await _open();
      await _refresh();
    } catch (e) {
      debugPrint('Could not open the collection: $e');
      _failed = true;
      _loading = false;
      notifyListeners();
      return;
    }
    await reducePhotos();
  }

  Future<void> _refresh() async {
    _caps = await _isar.tapas.where().findAll();
    _loading = false;
    notifyListeners();
  }

  Tapa? byId(int id) {
    for (final cap in _caps) {
      if (cap.id == id) return cap;
    }
    return null;
  }

  Future<void> save(Tapa cap) async {
    await _isar.writeTxn(() => _isar.tapas.put(cap));
    _caps = [..._caps.where((c) => c.id != cap.id), cap];
    notifyListeners();
  }

  Future<void> toggleFavourite(int id) async {
    final cap = await _isar.tapas.get(id);
    if (cap == null) return;
    cap.isFavorited = cap.isFavorited == 1 ? 0 : 1;
    await save(cap);
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() => _isar.tapas.delete(id));
    _caps = _caps.where((c) => c.id != id).toList();
    notifyListeners();
  }

  Future<void> deleteAll() async {
    await _isar.writeTxn(() => _isar.tapas.clear());
    await _refresh();
  }

  Future<File> exportTo(String tempPath) =>
      backup.exportDatabase(_isar, tempPath);

  Future<void> importFrom(File file, String directory) async {
    await backup.importDatabase(_isar, file, directory);
    // The copy may come from a version that stored the photos at full size.
    _settings.photosReduced = false;
    await _refresh();
  }

  /// Reduces the photos stored at full size, once.
  Future<void> reducePhotos() async {
    if (_settings.photosReduced || _photoProgress != null) return;
    try {
      _photoProgress = (done: 0, total: _caps.length);
      final reduced = await reduceStoredPhotos(_isar, onProgress: (done, total) {
        _photoProgress = (done: done, total: total);
        notifyListeners();
      });
      _settings.photosReduced = true;
      _photoProgress = null;
      if (reduced > 0) {
        await _refresh();
      } else {
        notifyListeners();
      }
    } catch (e) {
      // It will be tried again the next time the app starts.
      debugPrint('Could not reduce the photos: $e');
      _photoProgress = null;
      notifyListeners();
    }
  }
}
