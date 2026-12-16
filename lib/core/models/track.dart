class Track {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String albumId;
  final int trackNumber;
  final int discNumber;
  final Duration duration;
  final String filePath;
  final String? albumArtPath;
  final int year;
  final String? genre;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.trackNumber,
    required this.discNumber,
    required this.duration,
    required this.filePath,
    this.albumArtPath,
    this.year = 0,
    this.genre,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'album_id': albumId,
        'track_number': trackNumber,
        'disc_number': discNumber,
        'duration_ms': duration.inMilliseconds,
        'file_path': filePath,
        'album_art_path': albumArtPath,
        'year': year,
        'genre': genre,
      };

  factory Track.fromMap(Map<String, dynamic> map) => Track(
        id: map['id'] as String,
        title: map['title'] as String,
        artist: map['artist'] as String,
        album: map['album'] as String,
        albumId: map['album_id'] as String,
        trackNumber: map['track_number'] as int,
        discNumber: map['disc_number'] as int,
        duration: Duration(milliseconds: map['duration_ms'] as int),
        filePath: map['file_path'] as String,
        albumArtPath: map['album_art_path'] as String?,
        year: map['year'] as int? ?? 0,
        genre: map['genre'] as String?,
      );
}
