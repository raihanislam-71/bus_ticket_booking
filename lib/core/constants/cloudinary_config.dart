/// Centralized Cloudinary configuration for media uploads and delivery.
class CloudinaryConfig {
  CloudinaryConfig._();

  static const String cloudName = 'djn7veays';
  static const String uploadPreset = 'bus-image-preset';
  static const String folderName = 'bus-image';

  static const String imageUploadUrl =
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
}
