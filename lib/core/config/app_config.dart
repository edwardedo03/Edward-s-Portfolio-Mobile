class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment( // ini supaya api url pas production bisa di ubah lewat env
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:3000'
  );
}