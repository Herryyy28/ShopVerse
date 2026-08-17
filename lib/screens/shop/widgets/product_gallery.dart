import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shopverse/models/product.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/widgets/view_360_dialog.dart';
import 'package:shopverse/widgets/ar_preview_dialog.dart';
import 'package:shopverse/widgets/video_preview_dialog.dart';

class ProductGallery extends StatelessWidget {
  final List<String> allImages;
  final PageController pageController;
  final int currentImageIndex;
  final ValueChanged<int> onPageChanged;
  final Product product;
  final String? currentARModelUrl;

  const ProductGallery({
    super.key,
    required this.allImages,
    required this.pageController,
    required this.currentImageIndex,
    required this.onPageChanged,
    required this.product,
    this.currentARModelUrl,
  });

  Widget _buildMediaPill(
    IconData icon,
    String label,
    BuildContext context,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1C1C1E).withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.7),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF3A3A3C)
                    : const Color(0xFFE5E5EA),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isDark ? Colors.white : Colors.black,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SliverAppBar(
      expandedHeight: 450,
      backgroundColor: Colors.transparent,
      automaticallyImplyLeading: false,
      stretch: true,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Background color
            Container(
              color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7),
            ),

            // Carousel
            PageView.builder(
              controller: pageController,
              itemCount: allImages.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                return Hero(
                  tag: index == 0
                      ? 'product-${product.id}'
                      : 'product-img-$index',
                  child: CachedNetworkImage(
                    imageUrl: allImages[index],
                    fit: BoxFit.contain,
                    placeholder: (c, u) =>
                        const Center(child: CupertinoActivityIndicator()),
                    errorWidget: (c, u, e) => const Icon(
                      CupertinoIcons.photo,
                      size: 60,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                );
              },
            ),

            // Dot Indicators
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  allImages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: currentImageIndex == index ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: currentImageIndex == index
                          ? (isDark ? Colors.white : Colors.black)
                          : CupertinoColors.systemGrey4,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),

            // Advanced Media Pills (AR, 360, Video)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    if (product.view360Url != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildMediaPill(
                          CupertinoIcons.rotate_right,
                          '360° View',
                          context,
                          () {
                            final mock360Images = List.generate(
                              8,
                              (index) =>
                                  'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=80',
                            );
                            showDialog(
                              context: context,
                              builder: (_) =>
                                  View360Dialog(imageList: mock360Images),
                            );
                          },
                        ),
                      ),
                    if (currentARModelUrl != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildMediaPill(
                          CupertinoIcons.cube,
                          'View in AR',
                          context,
                          () {
                            showDialog(
                              context: context,
                              builder: (_) => ARPreviewDialog(
                                modelUrl: currentARModelUrl!,
                                productName: product.name,
                              ),
                            );
                          },
                        ),
                      ),
                    if (product.videoUrl != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildMediaPill(
                          CupertinoIcons.play_circle,
                          'Video',
                          context,
                          () {
                            showDialog(
                              context: context,
                              builder: (_) => VideoPreviewDialog(
                                videoUrl: product.videoUrl!,
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
