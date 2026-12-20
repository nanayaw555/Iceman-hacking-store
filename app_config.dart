class AppConfig {
  // Change this to the HTTPS URL of your deployed API.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://YOUR-API-HOST.example.com',
  );
  static const supportNumber = '+233545274761';
  static const paymentNumber = '+233550381372';
  static const storeName = 'ICEMAN EFOOTBALL STORE';
}
