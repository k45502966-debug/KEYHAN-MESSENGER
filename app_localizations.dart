import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('fa'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isFa => locale.languageCode == 'fa';

  String tr(String key) {
    final map = isFa ? _fa : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _fa = {
    'app_name': 'کیهان',
    'app_subtitle': 'ارتباطی فراتر از فاصله‌ها',
    'chats': 'گفتگوها',
    'calls': 'تماس‌ها',
    'contacts': 'مخاطبین',
    'settings': 'تنظیمات',
    'phone_login_title': 'ورود با شماره تلفن',
    'phone_login_desc': 'کشور خود را انتخاب کرده و شماره تلفن را وارد کنید تا کد تأیید ارسال شود.',
    'select_country': 'انتخاب کشور',
    'phone_number': 'شماره تلفن',
    'send_otp': 'ارسال کد تأیید',
    'verify_otp_title': 'تأیید شماره تلفن',
    'verify_otp_desc': 'کد ۶ رقمی ارسال‌شده را وارد کنید',
    'verify': 'تأیید و ادامه',
    'resend_code': 'ارسال مجدد کد',
    'profile_setup_title': 'تکمیل پروفایل کیهان',
    'display_name': 'نام و نام خانوادگی',
    'username': 'نام کاربری (انگلیسی)',
    'bio': 'بیوگرافی (اختیاری)',
    'save_profile': 'ذخیره و ورود به کیهان',
    'online': 'آنلاین',
    'offline': 'آفلاین',
    'typing': 'در حال تایپ...',
    'last_seen': 'آخرین بازدید',
    'e2ee_banner': 'پیام‌های این گفتگو با رمزنگاری سرتاسری X25519 + AES-GCM محافظت می‌شوند.',
    'type_message': 'پیام خود را بنویسید...',
    'reply': 'پاسخ',
    'forward': 'فوروارد',
    'edit': 'ویرایش',
    'delete_for_everyone': 'حذف برای همه',
    'edited': 'ویرایش‌شده',
    'deleted_message': 'این پیام حذف شده است',
    'voice_message': 'پیام صوتی',
    'photo': 'عکس',
    'video': 'ویدیو',
    'file': 'فایل',
    'sticker': 'استیکر',
    'stories': 'استوری‌های ۲۴ ساعته',
    'my_story': 'استوری من',
    'new_group': 'ایجاد گروه جدید',
    'group_name': 'نام گروه',
    'group_desc': 'توضیحات گروه',
    'add_members': 'افزودن اعضا',
    'invite_link': 'لینک دعوت گروه',
    'copy_link': 'کپی لینک دعوت',
    'join_by_link': 'عضویت با لینک دعوت',
    'search_users': 'جستجوی کاربران',
    'search_hint': 'جستجو با نام کاربری (@username)...',
    'voice_call': 'تماس صوتی',
    'video_call': 'تماس تصویری',
    'incoming_call': 'تماس ورودی',
    'calling': 'در حال برقراری تماس...',
    'connected': 'متصل شد',
    'accept': 'پاسخ',
    'reject': 'رد تماس',
    'hang_up': 'قطع تماس',
    'mute': 'میکروفون',
    'camera': 'دوربین',
    'speaker': 'بلندگو',
    'dark_mode': 'حالت شب (Dark Mode)',
    'language': 'زبان برنامه (فارسی / English)',
    'privacy_settings': 'تنظیمات حریم خصوصی',
    'devices': 'مدیریت دستگاه‌ها',
    'blocked_users': 'کاربران مسدودشده',
    'block_user': 'مسدود کردن کاربر',
    'unblock_user': 'رفع مسدودیت',
    'logout': 'خروج از حساب',
    'delete_account': 'حذف دائمی حساب کاربری',
    'cancel': 'انصراف',
    'confirm': 'تأیید',
    'save': 'ذخیره',
    'no_chats': 'هنوز گفتگویی ندارید. از بخش جستجو یا مخاطبین شروع کنید.',
    'no_calls': 'سابقه تماسی ثبت نشده است.',
  };

  static const Map<String, String> _en = {
    'app_name': 'KEYHAN',
    'app_subtitle': 'Communication Beyond Distances',
    'chats': 'Chats',
    'calls': 'Calls',
    'contacts': 'Contacts',
    'settings': 'Settings',
    'phone_login_title': 'Sign in with Phone',
    'phone_login_desc': 'Select your country and enter your phone number to receive an OTP code.',
    'select_country': 'Select Country',
    'phone_number': 'Phone Number',
    'send_otp': 'Send OTP Code',
    'verify_otp_title': 'Verify Phone Number',
    'verify_otp_desc': 'Enter the 6-digit verification code',
    'verify': 'Verify & Continue',
    'resend_code': 'Resend Code',
    'profile_setup_title': 'Set Up KEYHAN Profile',
    'display_name': 'Display Name',
    'username': 'Username (a-z, 0-9, _)',
    'bio': 'Bio (optional)',
    'save_profile': 'Save & Enter KEYHAN',
    'online': 'Online',
    'offline': 'Offline',
    'typing': 'Typing...',
    'last_seen': 'Last seen',
    'e2ee_banner': 'Messages in this chat are secured with X25519 + AES-GCM end-to-end encryption.',
    'type_message': 'Type a message...',
    'reply': 'Reply',
    'forward': 'Forward',
    'edit': 'Edit',
    'delete_for_everyone': 'Delete for everyone',
    'edited': 'edited',
    'deleted_message': 'This message was deleted',
    'voice_message': 'Voice message',
    'photo': 'Photo',
    'video': 'Video',
    'file': 'File',
    'sticker': 'Sticker',
    'stories': '24h Stories',
    'my_story': 'My Story',
    'new_group': 'Create Group',
    'group_name': 'Group Name',
    'group_desc': 'Group Description',
    'add_members': 'Add Members',
    'invite_link': 'Group Invite Link',
    'copy_link': 'Copy Invite Link',
    'join_by_link': 'Join via Invite Link',
    'search_users': 'Search Users',
    'search_hint': 'Search by @username...',
    'voice_call': 'Voice Call',
    'video_call': 'Video Call',
    'incoming_call': 'Incoming Call',
    'calling': 'Calling...',
    'connected': 'Connected',
    'accept': 'Accept',
    'reject': 'Decline',
    'hang_up': 'End Call',
    'mute': 'Mute',
    'camera': 'Camera',
    'speaker': 'Speaker',
    'dark_mode': 'Dark Mode',
    'language': 'Language (FA / EN)',
    'privacy_settings': 'Privacy Settings',
    'devices': 'Device Management',
    'blocked_users': 'Blocked Users',
    'block_user': 'Block User',
    'unblock_user': 'Unblock User',
    'logout': 'Log Out',
    'delete_account': 'Delete Account Permanently',
    'cancel': 'Cancel',
    'confirm': 'Confirm',
    'save': 'Save',
    'no_chats': 'No chats yet. Start a conversation from Search or Contacts.',
    'no_calls': 'No call history yet.',
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['fa', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
