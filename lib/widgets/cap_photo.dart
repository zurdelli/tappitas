import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Round photo of a cap, stored as base64.
class CapPhoto extends StatefulWidget {
  const CapPhoto(this.base64Photo, {super.key, this.size});

  final String? base64Photo;

  /// Diameter. Takes the available width when it is null.
  final double? size;

  @override
  State<CapPhoto> createState() => _CapPhotoState();
}

class _CapPhotoState extends State<CapPhoto> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(CapPhoto old) {
    super.didUpdateWidget(old);
    if (old.base64Photo != widget.base64Photo) _decode();
  }

  void _decode() {
    final photo = widget.base64Photo;
    try {
      _bytes = photo == null || photo.isEmpty ? null : base64Decode(photo);
    } on FormatException {
      _bytes = null;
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
        child: ClipOval(
          child: _bytes == null
              ? empty
              : LayoutBuilder(
                  builder: (context, constraints) => Image.memory(
                    _bytes!,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    // Decodes at the size shown, to save memory in the grid.
                    cacheWidth: (constraints.maxWidth *
                            MediaQuery.devicePixelRatioOf(context))
                        .ceil(),
                    errorBuilder: (_, _, _) => empty,
                  ),
                ),
        ),
      ),
    );
  }
}
