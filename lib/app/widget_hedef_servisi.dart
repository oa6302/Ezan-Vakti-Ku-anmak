import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Ana ekran widget'ina dokununca acilacak bolum (vakit, ayet, dua, vecize,
/// kissa, risale, zikir). Android hedefi intent ile verir; burada dinlenir.
class WidgetHedefServisi {
  WidgetHedefServisi._();
  static final WidgetHedefServisi instance = WidgetHedefServisi._();

  static const MethodChannel _kanal = MethodChannel('nur_pusulasi/widgets');

  /// Bekleyen hedef; islenince null yapilir.
  final ValueNotifier<String?> hedef = ValueNotifier(null);

  /// Ana sayfadaki bolumlerin anahtarlari (kaydirma icin).
  final Map<String, GlobalKey> _bolumler = {};
  GlobalKey anahtar(String bolum) =>
      _bolumler.putIfAbsent(bolum, () => GlobalKey(debugLabel: bolum));

  bool _kuruldu = false;

  /// Uygulama acikken gelen dokunuslari dinler, acilistaki hedefi alir.
  Future<void> baslat() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (!_kuruldu) {
      _kuruldu = true;
      _kanal.setMethodCallHandler((call) async {
        if (call.method == 'hedef') _ata(call.arguments);
      });
    }
    await hedefiAl();
  }

  Future<void> hedefiAl() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      _ata(await _kanal.invokeMethod<String>('hedefAl'));
    } catch (e) {
      debugPrint('Widget hedefi alinamadi: $e');
    }
  }

  void _ata(Object? deger) {
    final h = deger?.toString() ?? '';
    if (h.isNotEmpty) hedef.value = h;
  }

  /// Ana sayfada [bolum]e kaydirir; bolum henuz cizilmediyse sonraki karede
  /// bir kez daha dener.
  void kaydir(String bolum, {int deneme = 0}) {
    final ctx = _bolumler[bolum]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          alignment: 0.05);
      return;
    }
    if (deneme < 10) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => kaydir(bolum, deneme: deneme + 1));
    }
  }
}
