import 'dart:math';

import 'package:bhavapp/modules/home/home_controller.dart';
import 'package:bhavapp/modules/youtubeSample/model/youtube_video.dart';
import 'package:bhavapp/routes/page_identifier.dart';
import 'package:bhavapp/utils/utilsCommon.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/customImageLoader.dart';
import '../youtubeSample/controllers/youtube_controller.dart';
import '../youtubeSample/pages/youtubeplayerpage.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final ytController = Get.find<YouTubeController>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // YouTube section header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("YouTube videos",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => Get.toNamed(PageIdentifier.youtubepage.name),
                    child: Text("View All",
                        style: Theme.of(context).textTheme.titleMedium!
                            .copyWith(color: Theme.of(context).primaryColor)),
                  ),
                ],
              ),
            ),
          ),

          // Horizontal YouTube list
          SliverToBoxAdapter(
            child: Obx(() => SizedBox(
              height: 120,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: min(ytController.videos.length, 3),
                itemBuilder: (context, index) =>
                    _buildVideoCard(ytController.videos[index]),
              ),
            )),
          ),

          // Yatras header
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Text("Upcoming Yatras",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ),

          // Yatra list (virtualized via SliverList)
          Obx(() => SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = controller.items[index];
                return _yatraTile(
                  title: item.name ?? "",
                  date: "${UtilsCommon.formatDateAs(item.yatraStartAt ?? "", "dd MMM yyyy")} to ${UtilsCommon.formatDateAs(item.yatraEndAt ?? "", "dd MMM yyyy")}",
                  image: item.imageUrl ?? "",
                  onTap: () => Get.toNamed(
                    PageIdentifier.yatraDetails.name,
                    arguments: item.id,
                  ),
                );
              },
              childCount: controller.items.length,
            ),
          )),

          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  Widget _buildVideoCard(YouTubeVideo video) {
    return InkWell(
      onTap: () => Get.to(() => YouTubePlayerPage(videoId: video.videoId)),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: video.thumbnail,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: Colors.grey[200]),
            errorWidget: (_, __, ___) => Container(
              color: Colors.grey[300],
              child: const Icon(Icons.play_circle_outline),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _yatraTile({
    required String title,
    required String date,
    required String image,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomImageLoader(imageUrl: image, width: 80, height: 80),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(date, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFF1F1F1),
              child: Icon(Icons.arrow_forward, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
