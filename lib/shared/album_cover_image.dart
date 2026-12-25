import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/cover_service.dart';

class AlbumCoverImage extends ConsumerWidget {
  final String albumTitle;
  final String artist;
  final Uint8List? embeddedCover;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double fallbackSize;
  final Color? placeholderColor;

  const AlbumCoverImage({
    super.key,
    required this.albumTitle,
    required this.artist,
    this.embeddedCover,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.album_outlined,
    this.fallbackSize = 48,
    this.placeholderColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coverState = ref.watch(albumCoverProvider(
      CoverKey(albumTitle, artist, embeddedCover),
    ));

    final theme = Theme.of(context);
    final bgColor = placeholderColor ?? theme.colorScheme.surface;

    if (coverState.loading && embeddedCover == null) {
      return Container(
        width: width,
        height: height,
        color: bgColor,
        child: Center(
          child: SizedBox(
            width: fallbackSize * 0.5,
            height: fallbackSize * 0.5,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final bytes = coverState.bytes ?? embeddedCover;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(bytes, width: width, height: height, fit: fit);
    }

    return Container(
      width: width,
      height: height,
      color: bgColor,
      child: Icon(fallbackIcon, size: fallbackSize,
          color: theme.colorScheme.onSurface.withOpacity(0.2)),
    );
  }
}
