import 'track.dart';

class Album {
  final String id;
  final String title;
  final String artist;
  final int year;
  final String? coverPath;
  final int trackCount;
  final List<Track> tracks;

  const Album({
    required this.id,
    required this.title,
    required this.artist,
    this.year = 0,
    this.coverPath,
    this.trackCount = 0,
    this.tracks = const [],
  });

  List<Track> get sortedTracks {
    final sorted = List<Track>.from(tracks);
    sorted.sort((a, b) {
      final discCmp = a.discNumber.compareTo(b.discNumber);
      if (discCmp != 0) return discCmp;
      if (a.trackNumber > 0 && b.trackNumber > 0) {
        return a.trackNumber.compareTo(b.trackNumber);
      }
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
    return sorted;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'year': year,
        'cover_path': coverPath,
        'track_count': trackCount,
      };

  factory Album.fromMap(Map<String, dynamic> map, {List<Track> tracks = const []}) =>
      Album(
        id: map['id'] as String,
        title: map['title'] as String,
        artist: map['artist'] as String,
        year: map['year'] as int? ?? 0,
        coverPath: map['cover_path'] as String?,
        trackCount: map['track_count'] as int? ?? 0,
        tracks: tracks,
      );
}
