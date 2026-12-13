class AppConstants {
  AppConstants._();

  static const String appNameEn = 'KEYHAN';
  static const String appNameFa = 'کیهان';
  static const String appTaglineFa = 'ارتباطی فراتر از فاصله‌ها';
  static const String appTaglineEn = 'Communication Beyond Distances';
  static const String packageId = 'com.keyhan.messenger';
  static const String inviteBaseUrl = 'https://keyhan.app/join';

  static const Duration storyDuration = Duration(hours: 24);
  static const Duration typingTimeout = Duration(seconds: 5);
  static const int maxMessageLength = 4096;
  static const int maxMediaBytes = 50 * 1024 * 1024; // 50 MB

  static const List<Map<String, String>> countryCodes = [
    {'nameFa': 'ایران', 'nameEn': 'Iran', 'code': '+98', 'iso': 'IR', 'flag': '🇮🇷'},
    {'nameFa': 'امارات', 'nameEn': 'UAE', 'code': '+971', 'iso': 'AE', 'flag': '🇦🇪'},
    {'nameFa': 'ترکیه', 'nameEn': 'Turkey', 'code': '+90', 'iso': 'TR', 'flag': '🇹🇷'},
    {'nameFa': 'آلمان', 'nameEn': 'Germany', 'code': '+49', 'iso': 'DE', 'flag': '🇩🇪'},
    {'nameFa': 'بریتانیا', 'nameEn': 'United Kingdom', 'code': '+44', 'iso': 'GB', 'flag': '🇬🇧'},
    {'nameFa': 'آمریکا / کانادا', 'nameEn': 'USA / Canada', 'code': '+1', 'iso': 'US', 'flag': '🇺🇸'},
    {'nameFa': 'فرانسه', 'nameEn': 'France', 'code': '+33', 'iso': 'FR', 'flag': '🇫🇷'},
    {'nameFa': 'هلند', 'nameEn': 'Netherlands', 'code': '+31', 'iso': 'NL', 'flag': '🇳🇱'},
    {'nameFa': 'سوئد', 'nameEn': 'Sweden', 'code': '+46', 'iso': 'SE', 'flag': '🇸🇪'},
    {'nameFa': 'استرالیا', 'nameEn': 'Australia', 'code': '+61', 'iso': 'AU', 'flag': '🇦🇺'},
  ];

  static const List<Map<String, String>> stickerPack = [
    {'id': 'keyhan_rocket', 'label': 'پرتاب کیهانی', 'asset': 'assets/stickers/keyhan_rocket.svg'},
    {'id': 'keyhan_heart', 'label': 'قلب نوری', 'asset': 'assets/stickers/keyhan_heart.svg'},
    {'id': 'keyhan_wave', 'label': 'سلام', 'asset': 'assets/stickers/keyhan_wave.svg'},
    {'id': 'keyhan_star', 'label': 'ستاره', 'asset': 'assets/stickers/keyhan_star.svg'},
  ];

  static const List<String> quickEmojis = [
    '😀', '😂', '❤️', '🔥', '👍', '🙏', '🎉', '✨',
    '😍', '🤝', '🚀', '🌙', '⭐', '💎', '🎧', '📞',
    '👋', '💯', '🤩', '🥳', '😎', '🤔', '👏', '💜',
  ];
}
