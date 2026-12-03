import 'package:material_ui/material_ui.dart';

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
