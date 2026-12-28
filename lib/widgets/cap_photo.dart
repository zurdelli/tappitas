import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Decoded photos used recently, so that scrolling back or opening a cap does
/// not decode them again.
final _recentPhotos = <String, Uint8List>{};
const _maxRecentPhotos = 60;

Uint8List? _bytesOf(String? photo) {
  if (photo == null || photo.isEmpty) return null;
  try {
    // Taken out and put back, to keep the most recent ones last.
    final bytes = _recentPhotos.remove(photo) ?? base64Decode(photo);
    _recentPhotos[photo] = bytes;
    if (_recentPhotos.length > _maxRecentPhotos) {
      _recentPhotos.remove(_recentPhotos.keys.first);
    }
    return bytes;
  } on FormatException {
    return null;
  }
}

/// Round photo of a cap, stored as base64.
///
/// The photos usually show some background around the cap. It is hidden by
/// enlarging the photo a little and fading its edge out.
class CapPhoto extends StatefulWidget {
  const CapPhoto(this.base64Photo, {super.key, this.size, this.decodeSize});

  final String? base64Photo;

  /// Diameter. Takes the available width when it is null.
  final double? size;

  /// Size to decode the photo at. By default, the size shown.
  final double? decodeSize;

  @override
  State<CapPhoto> createState() => _CapPhotoState();
}

class _CapPhotoState extends State<CapPhoto> {
  static const _zoom = 1.08;
  static const _fade = RadialGradient(
    colors: [Colors.black, Colors.black, Colors.transparent],
    stops: [0, .86, 1],
  );

  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = _bytesOf(widget.base64Photo);
  }

  @override
  void didUpdateWidget(CapPhoto old) {
    super.didUpdateWidget(old);
    if (old.base64Photo != widget.base64Photo) {
      _bytes = _bytesOf(widget.base64Photo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final empty = ColoredBox(
      color: scheme.surfaceContainerHigh,
      child: Center(
        child: Icon(Icons.image_outlined, color: scheme.onSurfaceVariant),
      ),
    );

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AspectRatio(
        aspectRatio: 1,
        child: _bytes == null
            ? ClipOval(child: empty)
            : ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: _fade.createShader,
                child: ClipOval(
                  child: Transform.scale(
                    scale: _zoom,
                    child: LayoutBuilder(
                      builder: (context, constraints) => Image.memory(
                        _bytes!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        // Decodes at the size shown, to save memory.
                        cacheWidth:
                            ((widget.decodeSize ?? constraints.maxWidth) *
                                    MediaQuery.devicePixelRatioOf(context))
                                .ceil(),
                        errorBuilder: (_, _, _) => empty,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Photo that flies between the collection and the window of the cap.
class CapHero extends StatelessWidget {
  const CapHero({
    super.key,
    required this.tag,
    required this.base64Photo,
    required this.thumbnailSize,
    this.size,
  });

  final Object tag;
  final String? base64Photo;

  /// Diameter in the collection.
  final double thumbnailSize;

  /// Diameter here. By default, [thumbnailSize].
  final double? size;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      // While it flies it keeps the size already decoded for the collection,
      // instead of decoding the photo again on every frame.
      flightShuttleBuilder: (_, _, _, _, _) =>
          CapPhoto(base64Photo, decodeSize: thumbnailSize),
      child: CapPhoto(
        base64Photo,
        size: size ?? thumbnailSize,
        decodeSize: size ?? thumbnailSize,
      ),
    );
  }
}
