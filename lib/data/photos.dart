import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:isar_community/isar.dart';
import 'package:tappitas/models/tapa.dart';

/// Longest side of a stored photo, in pixels.
const int maxPhotoSide = 800;

/// Returns a smaller version of a base64 photo, or null if it must stay as is:
/// already small, not readable, or not lighter once reduced.
String? reducePhoto(String base64Photo) {
  try {
    final Uint8List bytes = base64Decode(base64Photo);
    // Reads only the header, so photos that are already small cost nothing.
    final info = img.findDecoderForData(bytes)?.startDecode(bytes);
    if (info == null) return null;
    if (info.width <= maxPhotoSide && info.height <= maxPhotoSide) return null;

    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final photo = img.bakeOrientation(decoded);
    final wide = photo.width >= photo.height;
    final small = img.copyResize(
      photo,
      width: wide ? maxPhotoSide : null,
      height: wide ? null : maxPhotoSide,
      interpolation: img.Interpolation.average,
    );
    final result = base64Encode(img.encodeJpg(small, quality: 85));
    return result.length < base64Photo.length ? result : null;
  } catch (_) {
    return null;
  }
}

/// Reduces the stored photos one by one. It can be interrupted at any point:
/// each photo is replaced in its own transaction.
Future<int> reduceStoredPhotos(
  Isar isar, {
  void Function(int done, int total)? onProgress,
}) async {
  final ids = await isar.tapas.where().idProperty().findAll();
  var reduced = 0;
  for (var i = 0; i < ids.length; i++) {
    final photo = (await isar.tapas.get(ids[i]))?.imagen;
    if (photo != null && photo.isNotEmpty) {
      final small = await _reduceInBackground(photo);
      if (small != null) {
        await isar.writeTxn(() async {
          // The cap may have changed while its photo was being reduced.
          final current = await isar.tapas.get(ids[i]);
          if (current == null || current.imagen != photo) return;
          current.imagen = small;
          await isar.tapas.put(current);
          reduced++;
        });
      }
    }
    onProgress?.call(i + 1, ids.length);
  }
  return reduced;
}

// Apart, so that the isolate receives the photo and nothing else.
Future<String?> _reduceInBackground(String photo) =>
    Isolate.run(() => reducePhoto(photo));
