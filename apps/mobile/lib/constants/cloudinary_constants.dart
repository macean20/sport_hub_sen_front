class CloudinaryConstants {
  static const String cloudName = 'dkq0cncyy';
  static const String uploadPreset = 'ml_default';
  static const String folder = 'sporthub';

  static const String uploadUrl =
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

  static bool get isConfigured =>
      cloudName.isNotEmpty && uploadPreset.isNotEmpty;
}