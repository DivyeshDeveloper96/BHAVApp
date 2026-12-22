import 'dart:convert';
import 'package:dio/dio.dart';

class YouTubeApiService {
  static const _baseUrl = 'https://www.googleapis.com/youtube/v3';
  final String apiKey;
  final Dio _dio = Dio();

  YouTubeApiService(this.apiKey);

  /// Pass [maxResults] to control how many items to fetch (3 for home, 10 for list page).
  Future<Map<String, dynamic>> fetchVideos({
    required String playlistId,
    int maxResults = 10,
    String? pageToken,
  }) async {
    final response = await _dio.get(
      '$_baseUrl/playlistItems',
      queryParameters: {
        'part': 'snippet',
        'maxResults': maxResults,
        'playlistId': playlistId,
        if (pageToken != null) 'pageToken': pageToken,
        'key': apiKey,
      },
    );
    return response.data as Map<String, dynamic>;
  }
}
