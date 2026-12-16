import 'package:on_audio_query/on_audio_query.dart';
import '../models/track.dart';
import '../models/album.dart';

class MusicScanner {
  static final _audioQuery = OnAudioQuery();

  static Future<bool> requestPermission() async {
    return await _audioQuery.permissionsStatus();
  }

  static Future<List<Album>> scanLibrary() async {
    final songs = await _audioQuery.querySongs(
      sortType: SongSortType.ALBUM,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    if (songs.isEmpty) return [];

    final albumMap = <int, List<SongModel>>{};
    for (final song in songs) {
      final albumId = song.albumId ?? 0;
      albumMap.putIfAbsent(albumId, () => []).add(song);
    }

    final albums = <Album>[];
    for (final entry in albumMap.entries) {
      final songsInAlbum = entry.value;
      final first = songsInAlbum.first;

      final tracks = songsInAlbum.map((s) => Track(
            id: s.id.toString(),
            title: s.title,
            artist: s.artist ?? '未知艺术家',
            album: s.album ?? '未知专辑',
            albumId: (s.albumId ?? 0).toString(),
            trackNumber: s.track ?? 0,
            discNumber: (s.getMap['disc_number'] as int?) ?? 1,
            duration: Duration(milliseconds: s.duration ?? 0),
            filePath: s.data,
            albumArtPath: null,
            year: (s.getMap['year'] as int?) ?? 0,
            genre: s.genre,
          )).toList();

      albums.add(Album(
        id: entry.key.toString(),
        title: first.album ?? '未知专辑',
        artist: first.artist ?? '未知艺术家',
        year: (first.getMap['year'] as int?) ?? 0,
        trackCount: tracks.length,
        tracks: tracks,
      ));
    }

    albums.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return albums;
  }

  static Future<List<int>> getAlbumArt(int albumId) async {
    try {
      final art = await _audioQuery.queryArtwork(albumId, ArtworkType.AUDIO);
      return art ?? [];
    } catch (_) {
      return [];
    }
  }
}
