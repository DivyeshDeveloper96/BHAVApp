import 'package:get/get.dart';
import '../model/youtube_video.dart';
import '../services/youtube_api_service.dart';

class YouTubeController extends GetxController {
  final YouTubeApiService api;

  YouTubeController(this.api);

  var videos = <YouTubeVideo>[].obs;
  var nextPageToken = ''.obs;
  var isLoading = false.obs;

  final String uploadsPlaylistId = 'UUAjbXXOyV673M85ei4Phf-g';

  @override
  void onInit() {
    super.onInit();
    fetchMore(maxResults: 3); // Only fetch what home needs initially
  }

  Future<void> fetchMore({int maxResults = 10}) async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      final data = await api.fetchVideos(
        playlistId: uploadsPlaylistId,
        maxResults: maxResults,
        pageToken: nextPageToken.value.isEmpty ? null : nextPageToken.value,
      );

      nextPageToken.value = data['nextPageToken'] ?? '';
      final items = (data['items'] as List)
          .map((e) => YouTubeVideo.fromJson(e))
          .toList();
      videos.addAll(items);
    } catch (_) {
      // Silently fail — videos section just stays empty
    } finally {
      isLoading.value = false;
    }
  }
}
