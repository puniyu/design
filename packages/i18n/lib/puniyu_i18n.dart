import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'src/messages.dart';

class PuniyuLocalizations {
  const PuniyuLocalizations._(this.locale);

  static const fallback = PuniyuLocalizations._('zh-CN');
  static const LocalizationsDelegate<PuniyuLocalizations> delegate =
      _PuniyuLocalizationsDelegate();
  static const supportedLocales = [
    Locale('zh', 'CN'),
    Locale('zh', 'TW'),
    Locale('en', 'US'),
    Locale('ja', 'JP'),
  ];

  final String locale;

  static PuniyuLocalizations of(BuildContext context) {
    return Localizations.of<PuniyuLocalizations>(
          context,
          PuniyuLocalizations,
        ) ??
        _resolve(Localizations.maybeLocaleOf(context));
  }

  static PuniyuLocalizations _resolve(Locale? locale) {
    return switch (locale?.languageCode) {
      'en' => const PuniyuLocalizations._('en-US'),
      'ja' => const PuniyuLocalizations._('ja-JP'),
      'zh'
          when locale?.scriptCode == 'Hant' ||
              (locale?.scriptCode != 'Hans' &&
                  const {'TW', 'HK', 'MO'}.contains(locale?.countryCode)) =>
        const PuniyuLocalizations._('zh-TW'),
      _ => fallback,
    };
  }

  static final _placeholder = RegExp(r'\{(\w+)\}');

  String t(String key, [Map<String, Object?> params = const {}]) {
    final text =
        messages[locale]?[key] ?? messages[fallback.locale]?[key] ?? key;
    if (params.isEmpty) return text;
    return text.replaceAllMapped(_placeholder, (match) {
      final name = match[1]!;
      return params.containsKey(name) ? '${params[name]}' : match[0]!;
    });
  }
}

class _PuniyuLocalizationsDelegate
    extends LocalizationsDelegate<PuniyuLocalizations> {
  const _PuniyuLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => PuniyuLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<PuniyuLocalizations> load(Locale locale) =>
      SynchronousFuture(PuniyuLocalizations._resolve(locale));

  @override
  bool shouldReload(_PuniyuLocalizationsDelegate old) => false;
}
