enum AppLocale {
  vi('vi'),
  en('en');

  const AppLocale(this.languageCode);

  final String languageCode;

  static AppLocale fromLanguageCode(String? code) {
    return switch (code) {
      'en' => AppLocale.en,
      _ => AppLocale.vi,
    };
  }
}

