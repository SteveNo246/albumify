import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/cover_service.dart';

class AlbumCoverImage extends ConsumerWidget {
  final String albumId;
  final String albumTitle;
  final String artist;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double fallbackSize;
  final Color? placeholderColor;

  const AlbumCoverImage({
    super.key,
    required this.albumId,
    required this.albumTitle,
    required this.artist,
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
      CoverKey(albumId, albumTitle, artist),
    ));

    final theme = Theme.of(context);
    final bgColor = placeholderColor ?? theme.colorScheme.surface;

    if (coverState.loading) {
      return Container(
        width: width,
        height: height,
        color: bgColor,
        child: Center(
          child: Icon(fallbackIcon, size: fallbackSize,
              color: theme.colorScheme.onSurface.withOpacity(0.15)),
        ),
      );
    }

    final bytes = coverState.bytes;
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
