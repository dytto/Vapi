import "dart:convert";
import "package:dio/dio.dart";

class SpotifyService {
  static final SpotifyService _instance = SpotifyService._internal();
  factory SpotifyService() => _instance;
  SpotifyService._internal();

  static const String _clientId = "5004ec3493f245caa98fd87c1ab80707";
  static const String _clientSecret = "a25c6d9274224045b985d2ffd8ad0c09";
  static const String _tokenUrl = "https://accounts.spotify.com/api/token";
  static const String _baseUrl = "https://api.spotify.com/v1";

  final Dio _dio = Dio();
  String? _accessToken;
  DateTime? _tokenExpiry;

  Future<String> _getToken() async {
    if (_accessToken == null ||
        _tokenExpiry == null ||
        DateTime.now().isAfter(_tokenExpiry!)) {
      await _authenticate();
    }
    return _accessToken!;
  }

  Future<void> _authenticate() async {
    final credentials = base64Encode(utf8.encode("$_clientId:$_clientSecret"));

    final authDio = Dio();
    final response = await authDio.post(
      _tokenUrl,
      data: "grant_type=client_credentials",
      options: Options(
        headers: {
          "Authorization": "Basic $credentials",
          "Content-Type": "application/x-www-form-urlencoded",
        },
      ),
    );
    _accessToken = response.data["access_token"] as String;
    final expiresIn = response.data["expires_in"] as int;
    _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn - 60));
  }

  Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {"Authorization": "Bearer $token"};
  }

  Future<List<Map<String, dynamic>>> search(String query) async {
    final headers = await _headers();
    final response = await _dio.get(
      "$_baseUrl/search",
      queryParameters: {
        "q": query.trim(),
        "type": "track",
        "limit": "10",
        "market": "BR",
      },
      options: Options(headers: headers),
    );

    final items = response.data["tracks"]["items"] as List<dynamic>;
    return items
        .where((item) => item != null)
        .map((item) => item as Map<String, dynamic>)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getFeaturedPlaylists() async {
    final headers = await _headers();
    final response = await _dio.get(
      "$_baseUrl/search",
      queryParameters: {
        "q": "year:2024-2025",
        "type": "album",
        "limit": "10",
        "market": "BR",
      },
      options: Options(headers: headers),
    );

    final items = response.data["albums"]["items"] as List<dynamic>;
    return items
        .where((item) => item != null)
        .map((item) => item as Map<String, dynamic>)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getAlbumTracks(String albumId) async {
    final headers = await _headers();

    final albumResponse = await _dio.get(
      "$_baseUrl/albums/$albumId",
      options: Options(headers: headers),
    );
    final albumData = albumResponse.data as Map<String, dynamic>;

    final tracksResponse = await _dio.get(
      "$_baseUrl/albums/$albumId/tracks",
      queryParameters: {"limit": 20},
      options: Options(headers: headers),
    );

    final items = tracksResponse.data["items"] as List<dynamic>;
    return items
        .where((item) => item != null)
        .map((item) {
          final track = Map<String, dynamic>.from(item as Map<String, dynamic>);
          track['album'] = {
            'name': albumData['name'],
            'images': albumData['images'],
            'id': albumId,
          };
          track['popularity'] = albumData['popularity'] ?? 0;
          return track;
        })
        .toList();
  }

  Future<List<Map<String, dynamic>>> getPlaylistTracks(String playlistId) async {
    final headers = await _headers();
    final response = await _dio.get(
      "$_baseUrl/playlists/$playlistId/tracks",
      queryParameters: {"limit": 20},
      options: Options(headers: headers),
    );

    final items = response.data["items"] as List<dynamic>;
    return items
        .where((item) => item != null && item["track"] != null)
        .map((item) => item["track"] as Map<String, dynamic>)
        .toList();
  }
}