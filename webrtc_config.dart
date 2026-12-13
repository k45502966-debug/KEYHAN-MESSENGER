/// پیکربندی سرورهای STUN و TURN برای برقراری تماس صوتی و تصویری واقعی WebRTC
/// برای محیط تولید و عبور از NATهای سخت‌گیرانه (مانند اینترنت موبایل)،
/// مشخصات سرور TURN اختصاصی خود (Coturn یا Metered / Xirsys) را از طریق
/// --dart-define یا فایل تنظیمات محیطی تزریق کنید تا هیچ رمز عبوری در کد عمومی نماند.
class WebRtcConfig {
  WebRtcConfig._();

  static const String turnUrl = String.fromEnvironment('KEYHAN_TURN_URL');
  static const String turnUsername = String.fromEnvironment('KEYHAN_TURN_USER');
  static const String turnPassword = String.fromEnvironment('KEYHAN_TURN_PASS');

  static Map<String, dynamic> get iceConfiguration {
    final iceServers = <Map<String, dynamic>>[
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      {'urls': 'stun:stun2.l.google.com:19302'},
    ];

    if (turnUrl.isNotEmpty) {
      iceServers.add({
        'urls': turnUrl,
        if (turnUsername.isNotEmpty) 'username': turnUsername,
        if (turnPassword.isNotEmpty) 'credential': turnPassword,
      });
    }

    return {
      'iceServers': iceServers,
      'sdpSemantics': 'unified-plan',
    };
  }

  static const Map<String, dynamic> offerSdpConstraints = {
    'mandatory': {
      'OfferToReceiveAudio': true,
      'OfferToReceiveVideo': true,
    },
    'optional': [],
  };

  static const Map<String, dynamic> audioOnlyConstraints = {
    'audio': true,
    'video': false,
  };

  static const Map<String, dynamic> videoCallConstraints = {
    'audio': true,
    'video': {
      'facingMode': 'user',
      'width': {'ideal': 1280},
      'height': {'ideal': 720},
      'frameRate': {'ideal': 30},
    },
  };
}
