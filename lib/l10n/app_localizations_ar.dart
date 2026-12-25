// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navServers => 'الخوادم';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get statusDisconnected => 'غير متصل';

  @override
  String get statusConnecting => 'جاري الاتصال…';

  @override
  String get statusConnected => 'محمي';

  @override
  String get statusReconnecting => 'إعادة الاتصال…';

  @override
  String get tapToConnect => 'اضغط للاتصال';

  @override
  String get tapToDisconnect => 'اضغط لقطع الاتصال';

  @override
  String get smartAutoConnect => 'اتصال ذكي تلقائي (الأسرع)';

  @override
  String get downloadSpeed => 'التحميل';

  @override
  String get uploadSpeed => 'الرفع';

  @override
  String get durationLabel => 'المدة';

  @override
  String get protocolLabel => 'البروتوكول';

  @override
  String get selectedLocation => 'الموقع المحدد';

  @override
  String get noServerSelected => 'لم يتم اختيار خادم';

  @override
  String get selectServerHint => 'اختر خادماً أو اضغط الاتصال الذكي التلقائي';

  @override
  String get serversTitle => 'الخوادم';

  @override
  String get searchHint => 'ابحث عن دولة أو مدينة أو عقدة…';

  @override
  String get favoritesOnly => 'المفضلة';

  @override
  String get pingAll => 'فحص السرعة';

  @override
  String lastUpdated(String time) {
    return 'آخر تحديث: $time';
  }

  @override
  String get neverUpdated => 'لم يتم التحديث بعد';

  @override
  String get refreshSubscription => 'تحديث الاشتراك';

  @override
  String get importServer => 'استيراد خادم';

  @override
  String get importTitle => 'استيراد خادم خاص';

  @override
  String get importHint =>
      'الصق رابط vless:// أو hysteria2:// أو trojan:// أو wg:// أو Base64 أو JSON';

  @override
  String get importAction => 'تحقق واستيراد';

  @override
  String get scanQrHint => 'مسح رمز QR';

  @override
  String get qrOptionalNote =>
      'الصق نص رمز QR أو فعّل mobile_scanner في pubspec.yaml للمسح المباشر بالكاميرا.';

  @override
  String importSuccess(int count) {
    return 'تم استيراد $count خادم بأمان.';
  }

  @override
  String get importFailed => 'إعدادات الخادم غير صالحة أو غير مدعومة.';

  @override
  String get noServersFound => 'لا توجد خوادم مطابقة متاحة.';

  @override
  String nodesCount(int count) {
    return '$count عقدة';
  }

  @override
  String citiesCount(int count) {
    return '$count مدينة';
  }

  @override
  String bestLatency(int ms) {
    return '$ms مللي ثانية';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get sectionTunnel => 'النفق والبروتوكول';

  @override
  String get sectionSubscription => 'التحديث التلقائي للاشتراك';

  @override
  String get sectionSecurity => 'الأمان والخصوصية';

  @override
  String get sectionAppearance => 'المظهر واللغة';

  @override
  String get sectionAbout => 'حول التطبيق والتشخيص';

  @override
  String get protocolAuto => 'تلقائي (موصى به)';

  @override
  String get subscriptionUrl => 'رابط الاشتراك (HTTPS)';

  @override
  String get subscriptionPin => 'بصمة الشهادة SPKI SHA-256 (اختياري)';

  @override
  String get updateInterval => 'فترة التحديث';

  @override
  String everyHours(int hours) {
    return 'كل $hours ساعات';
  }

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get splitTunneling => 'تقسيم النفق (استثناء التطبيقات)';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count تطبيق يستثني نفق VPN';
  }

  @override
  String get dnsLeakProtection => 'حماية تسرب DNS (DoH/DoT)';

  @override
  String get dnsLeakProtectionSubtitle =>
      'توجيه جميع استعلامات DNS داخل النفق المشفر';

  @override
  String get ipv6LeakProtection => 'حظر تسرب IPv6';

  @override
  String get ipv6LeakProtectionSubtitle => 'حجز IPv6 داخل TUN لمنع تجاوز النفق';

  @override
  String get killSwitch => 'مفتاح الإيقاف Kill Switch والحماية الدائمة';

  @override
  String get killSwitchSubtitle =>
      'الاحتفاظ بواجهة TUN أثناء إعادة الاتصال لمنع التسرب';

  @override
  String get killSwitchGuide => 'فتح إعدادات VPN الدائم في أندرويد';

  @override
  String get killSwitchGuideSubtitle =>
      'فعّل خيار «VPN يعمل دائمًا» و«حظر الاتصالات بدون VPN»';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get darkModeSubtitle => 'واجهة داكنة سريعة ومنخفضة الاستهلاك';

  @override
  String get language => 'اللغة';

  @override
  String get diagnostics => 'التشخيص وحالة الأمان';

  @override
  String get diagnosticsSubtitle => 'لا يتم عرض أي بيانات حساسة';

  @override
  String get nativeCoreStatus => 'النواة الأصلية';

  @override
  String get coreBundled => 'libbox.aar مدمج';

  @override
  String get coreStub => 'وضع تجريبي (أضف libbox.aar)';

  @override
  String get httpsOnlyError => 'يُسمح بروابط HTTPS فقط.';

  @override
  String syncComplete(int working) {
    return 'تمت مزامنة $working خادم يعمل.';
  }

  @override
  String get syncFailed => 'فشل تحديث الاشتراك. تم الاحتفاظ بالخوادم المخزنة.';

  @override
  String get vpnPermissionDenied => 'تم رفض إذن VPN.';

  @override
  String get loadLow => 'منخفض';

  @override
  String get loadMedium => 'متوسط';

  @override
  String get loadHigh => 'مرتفع';

  @override
  String get offline => 'غير متصل';

  @override
  String get close => 'إغلاق';

  @override
  String get delete => 'حذف';

  @override
  String get clearAll => 'مسح';

  @override
  String get copySafe => 'تم التحقق الأمني';

  @override
  String get autoSyncLabel => 'مزامنة تلقائية';

  @override
  String repoVersionLabel(String version) {
    return 'إصدار القائمة $version';
  }

  @override
  String lastSyncedLabel(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get manualRefresh => 'تحديث';

  @override
  String get syncUpToDate => 'القائمة محدّثة بالفعل (304)';

  @override
  String get serverUpdatedBanner =>
      'تم تحديث القائمة — الخادم المتصل حالياً لم يعد موجوداً في المستودع.';

  @override
  String get switchServerAction => 'تبديل';

  @override
  String get keepCurrentAction => 'البقاء على الحالي';
}
