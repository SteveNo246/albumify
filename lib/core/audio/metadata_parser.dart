import 'dart:typed_data';
import 'package:on_audio_query/on_audio_query.dart';
import '../models/track.dart';
import '../models/album.dart';

class MusicScanner {
  static final _audioQuery = OnAudioQuery();

  static Future<bool> requestPermission() async {
    return await _audioQuery.permissionsStatus();
  }

  static Future<List<Album>> scanLibrary({Set<String>? blacklist}) async {
    final songs = await _audioQuery.querySongs(
      sortType: SongSortType.ALBUM,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    if (songs.isEmpty) return [];

    // Group by album name only (case-insensitive).
    // Different artists within the same album (compilations, feat.) stay together.
    final albumMap = <String, List<SongModel>>{};
    for (final song in songs) {
      final albumName = (song.album ?? '未知专辑').toLowerCase().trim();
      if (blacklist != null && blacklist.contains(albumName)) continue;
      albumMap.putIfAbsent(albumName, () => []).add(song);
    }

    final albums = <Album>[];
    for (final entry in albumMap.entries) {
      final songsInAlbum = entry.value;
      final first = songsInAlbum.first;

      // Pick the most common artist as the album-level artist
      final artistCounts = <String, int>{};
      for (final s in songsInAlbum) {
        final a = s.artist ?? '未知艺术家';
        artistCounts[a] = (artistCounts[a] ?? 0) + 1;
      }
      final albumArtist = artistCounts.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;

      final tracks = songsInAlbum.map((s) => Track(
            id: s.id.toString(),
            title: s.title,
            artist: s.artist ?? '未知艺术家',
            album: s.album ?? '未知专辑',
            albumId: entry.key,
            trackNumber: s.track ?? 0,
            discNumber: _getIntFromMap(s, 'disc_number') ?? 1,
            duration: Duration(milliseconds: s.duration ?? 0),
            filePath: s.data,
            year: _getIntFromMap(s, 'year') ?? 0,
            genre: s.genre,
          )).toList();

      albums.add(Album(
        id: entry.key,
        title: first.album ?? '未知专辑',
        artist: albumArtist,
        year: _getIntFromMap(first, 'year') ?? 0,
        trackCount: tracks.length,
        tracks: tracks,
      ));
    }

    albums.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return albums;
  }

  static int? _getIntFromMap(SongModel song, String key) {
    try {
      final val = song.getMap[key];
      if (val is int) return val;
      if (val is String) return int.tryParse(val);
    } catch (_) {}
    return null;
  }

  /// Get album artwork bytes for a given song ID.
  /// on_audio_query requires songId (not albumId) for ArtworkType.AUDIO.
  static Future<Uint8List?> getSongArt(int songId) async {
    try {
      return await _audioQuery.queryArtwork(songId, ArtworkType.AUDIO);
    } catch (_) {
      return null;
    }
  }

  /// Get album artwork using the first song's ID from an album.
  static Future<Uint8List?> getAlbumArtByFirstSong(String albumKey) async {
    try {
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.ALBUM,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      for (final s in songs) {
        final name = (s.album ?? '').toLowerCase().trim();
        if (name == albumKey) {
          return await getSongArt(s.id);
        }
      }
    } catch (_) {}
    return null;
  }
}
