import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import '../services/cloudinary_service.dart';

/// Displays a Cloudinary-hosted image, resolving compressed URLs to original.
class CloudinaryImage extends StatelessWidget {
  const CloudinaryImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.useOriginal = true,
    this.placeholder,
    this.errorWidget,
  });

  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final bool useOriginal;
  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = useOriginal
        ? CloudinaryService.getOriginalImageUrl(imageUrl)
        : CloudinaryService.getCompressedImageUrl(imageUrl);

    return Image.network(
      resolvedUrl,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder ??
            const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
      },
      errorBuilder: (context, error, stackTrace) {
        return errorWidget ??
            const Center(
              child: Icon(Icons.broken_image_outlined),
            );
      },
    );
  }
}

/// Renders a bus image from Cloudinary URL, local asset, or fallback icon.
class AppBusImage extends StatelessWidget {
  const AppBusImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final trimmed = imagePath.trim();
    final fallback = _buildFallback(context);

    if (trimmed.isEmpty) return fallback;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return CloudinaryImage(
        imageUrl: trimmed,
        width: width,
        height: height,
        fit: fit,
        errorWidget: fallback,
      );
    }

    return Image.asset(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
    );
  }

  Widget _buildFallback(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    return Container(
      width: width,
      height: height,
      color: isDark ? AppColors.cardDark : const Color(0xFFEAF1FF),
      child: Icon(
        Icons.directions_bus_rounded,
        size: 36,
        color: isDark ? AppColors.paleBlue : AppColors.navy,
      ),
    );
  }
}
