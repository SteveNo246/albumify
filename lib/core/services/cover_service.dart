import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:on_audio_query/on_audio_query.dart';
import 'package:path_provider/path_provider.dart';

const _coverSizeThreshold = 800;
const _cacheDirName = 'album_covers';
const _mbBaseUrl = 'https://musicbrainz.org/ws/2';
const _caaBaseUrl = 'https://coverartarchive.org';
const _userAgent = 'Albumify/2.3 (https://github.com/SteveNo246/albumify)';

class CoverService {
  final Map<String, Uint8List> _memoryCache = {};
  final Map<String, bool> _failedLookup = {};
  final _audioQuery = OnAudioQuery();
  Directory? _cacheDir;
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    final appDir = await getApplicationCacheDirectory();
    _cacheDir = Directory('${appDir.path}/$_cacheDirName');
    if (!await _cacheDir!.exists()) await _cacheDir!.create(recursive: true);
    _initialized = true;
  }

  String _cacheKey(String albumId) => albumId;

  Future<File> _cacheFile(String key) async {
    await _ensureInit();
    return File('${_cacheDir!.path}/$key.jpg');
  }

  int _getImageDimensions(Uint8List bytes) {
    try {
      if (bytes.length < 4) return 0;
      if (bytes[0] == 0xFF && bytes[1] == 0xD8) {
        var offset = 2;
        while (offset < bytes.length - 9) {
          if (bytes[offset] != 0xFF) break;
          final marker = bytes[offset + 1];
          if (marker == 0xC0 || marker == 0xC1 || marker == 0xC2) {
            final height = (bytes[offset + 5] << 8) | bytes[offset + 6];
            final width = (bytes[offset + 7] << 8) | bytes[offset + 8];
            return width < height ? width : height;
          }
          if (offset + 3 >= bytes.length) break;
          final segLen = (bytes[offset + 2] << 8) | bytes[offset + 3];
          offset += 2 + segLen;
        }
      }
      if (bytes.length > 24 && bytes[0] == 0x89 && bytes[1] == 0x50) {
        final width = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
        final height = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
        return width < height ? width : height;
      }
    } catch (_) {}
    return 0;
  }

  bool _needsHighResCover(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) return true;
    final dim = _getImageDimensions(bytes);
    if (dim == 0) return bytes.length < 50 * 1024;
    return dim < _coverSizeThreshold;
  }

  Future<Uint8List?> _getEmbeddedCover(String albumId) async {
    try {
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.ALBUM,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      for (final s in songs) {
        final name = (s.album ?? '').toLowerCase().trim();
        if (name == albumId) {
          return await _audioQuery.queryArtwork(s.id, ArtworkType.AUDIO);
        }
      }
    } catch (e) {
      debugPrint('CoverService: embedded cover lookup failed: $e');
    }
    return null;
  }

  Future<Uint8List?> getCover({
    required String albumId,
    required String albumTitle,
    required String artist,
  }) async {
    final key = _cacheKey(albumId);

    if (_memoryCache.containsKey(key)) return _memoryCache[key];

    final cacheFile = await _cacheFile(key);
    if (await cacheFile.exists()) {
      final bytes = await cacheFile.readAsBytes();
      _memoryCache[key] = bytes;
      return bytes;
    }

    final embedded = await _getEmbeddedCover(albumId);

    if (!_needsHighResCover(embedded)) {
      if (embedded != null) {
        _memoryCache[key] = embedded;
        await cacheFile.writeAsBytes(embedded);
      }
      return embedded;
    }

    if (_failedLookup.containsKey(key)) {
      if (embedded != null) {
        _memoryCache[key] = embedded;
        await cacheFile.writeAsBytes(embedded);
      }
      return embedded;
    }

    final hiRes = await _fetchFromNetwork(albumTitle, artist);
    if (hiRes != null) {
      _memoryCache[key] = hiRes;
      await cacheFile.writeAsBytes(hiRes);
      return hiRes;
    }

    _failedLookup[key] = true;
    if (embedded != null) {
      _memoryCache[key] = embedded;
      await cacheFile.writeAsBytes(embedded);
    }
    return embedded;
  }

  Future<Uint8List?> _fetchFromNetwork(String albumTitle, String artist) async {
    try {
      final query = Uri.encodeComponent('$albumTitle $artist');
      final mbUrl = Uri.parse(
        '$_mbBaseUrl/release-group?query=$query&fmt=json&limit=3',
      );
      final mbResp = await http
          .get(mbUrl, headers: {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 8));

      if (mbResp.statusCode != 200) return null;

      final mbData = jsonDecode(mbResp.body) as Map<String, dynamic>;
      final groups = mbData['release-groups'] as List<dynamic>?;
      if (groups == null || groups.isEmpty) return null;

      for (final group in groups.take(3)) {
        final mbid = group['id'] as String?;
        if (mbid == null) continue;

        final cover = await _fetchCoverArt(mbid);
        if (cover != null) return cover;
      }
    } catch (e) {
      debugPrint('CoverService: MusicBrainz lookup failed: $e');
    }
    return null;
  }

  Future<Uint8List?> _fetchCoverArt(String mbid) async {
    try {
      final caaUrl = Uri.parse('$_caaBaseUrl/release-group/$mbid/front-500');
      final resp = await http
          .get(caaUrl, headers: {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 10));

      if (resp.statusCode == 200 && resp.bodyBytes.length > 10 * 1024) {
        return resp.bodyBytes;
      }

      final fullUrl = Uri.parse('$_caaBaseUrl/release-group/$mbid/front-1200');
      final fullResp = await http
          .get(fullUrl, headers: {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 10));

      if (fullResp.statusCode == 200 && fullResp.bodyBytes.length > 10 * 1024) {
        return fullResp.bodyBytes;
      }
    } catch (e) {
      debugPrint('CoverService: CAA fetch failed for $mbid: $e');
    }
    return null;
  }

  void clearMemoryCache() => _memoryCache.clear();
}

final coverServiceProvider = Provider<CoverService>((ref) => CoverService());

class CoverState {
  final Uint8List? bytes;
  final bool loading;
  const CoverState({this.bytes, this.loading = false});
}

final albumCoverProvider =
    StateNotifierProvider.family<CoverNotifier, CoverState, CoverKey>(
  (ref, key) => CoverNotifier(ref, key),
);

class CoverKey {
  final String albumId;
  final String albumTitle;
  final String artist;
  const CoverKey(this.albumId, this.albumTitle, this.artist);

  @override
  bool operator ==(Object other) =>
      other is CoverKey && other.albumId == albumId;

  @override
  int get hashCode => albumId.hashCode;
}

class CoverNotifier extends StateNotifier<CoverState> {
  final Ref _ref;
  final CoverKey _key;

  CoverNotifier(this._ref, this._key) : super(const CoverState(loading: true)) {
    _load();
  }

  Future<void> _load() async {
    final service = _ref.read(coverServiceProvider);
    final result = await service.getCover(
      albumId: _key.albumId,
      albumTitle: _key.albumTitle,
      artist: _key.artist,
    );
    if (mounted) state = CoverState(bytes: result);
  }
}
