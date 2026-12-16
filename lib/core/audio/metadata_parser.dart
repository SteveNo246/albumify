import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import '../models/track.dart';
import '../models/album.dart';

class MetadataParser {
  static const _audioExtensions = {
    '.mp3', '.flac', '.aac', '.m4a', '.ogg', '.opus',
    '.wav', '.wma', '.alac', '.ape', '.aiff', '.aif',
  };

  static bool isAudioFile(String path) {
    final ext = p.extension(path).toLowerCase();
    return _audioExtensions.contains(ext);
  }

  static Future<List<Track>> scanDirectory(String dirPath) async {
    final dir = Directory(dirPath);
    if (!await dir.exists()) return [];

    final files = await dir
        .list(recursive: true)
        .where((e) => e is File && isAudioFile(e.path))
        .cast<File>()
        .toList();

    final tracks = <Track>[];
    for (final file in files) {
      try {
        final track = await parseFile(file);
        if (track != null) tracks.add(track);
      } catch (e) {
        debugPrint('Failed to parse ${file.path}: $e');
      }
    }
    return tracks;
  }

  static Future<Track?> parseFile(File file) async {
    final stat = await file.stat();
    final fileName = p.basenameWithoutExtension(file.path);

    // Basic metadata from filename — full tag parsing uses metadata_god at app level
    final parts = fileName.split('-');
    String title = fileName;
    String artist = 'Unknown Artist';
    if (parts.length >= 2) {
      artist = parts[0].trim();
      title = parts.sublist(1).join('-').trim();
    }

    // Try to extract track number from filename pattern like "01 Title" or "01 - Title"
    int trackNumber = 0;
    final trackNumMatch = RegExp(r'^(\d+)\s*[-.]?\s*').firstMatch(fileName);
    if (trackNumMatch != null) {
      trackNumber = int.tryParse(trackNumMatch.group(1)!) ?? 0;
    }

    final albumDir = p.dirname(file.path);
    final albumName = p.basename(albumDir);

    return Track(
      id: file.path.hashCode.toString(),
      title: title,
      artist: artist,
      album: albumName,
      albumId: albumDir.hashCode.toString(),
      trackNumber: trackNumber,
      discNumber: 1,
      duration: Duration.zero, // Will be updated by just_audio on load
      filePath: file.path,
      year: 0,
    );
  }

  static List<Album> groupByAlbum(List<Track> tracks) {
    final albumMap = <String, List<Track>>{};
    for (final track in tracks) {
      albumMap.putIfAbsent(track.albumId, () => []).add(track);
    }

    return albumMap.entries.map((entry) {
      final first = entry.value.first;
      return Album(
        id: entry.key,
        title: first.album,
        artist: first.artist,
        trackCount: entry.value.length,
        tracks: entry.value,
      );
    }).toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  }
}
