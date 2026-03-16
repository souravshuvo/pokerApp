class AppConstants {
  // Change this to your server IP/domain
  static const String baseUrl = 'https://pokerroyal.up.railway.app';
  static const String socketUrl = 'https://pokerroyal.up.railway.app';

  // API Endpoints
  static const String loginEndpoint = '/api/auth/login';
  static const String registerEndpoint = '/api/auth/register';
  static const String profileEndpoint = '/api/auth/profile';
  static const String tablesEndpoint = '/api/tables';
  static const String walletEndpoint = '/api/wallet';
  static const String transactionsEndpoint = '/api/wallet/transactions';
  static const String buyChipsEndpoint = '/api/wallet/buy';

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // Game constants
  static const int defaultBigBlind = 20;
  static const int defaultSmallBlind = 10;
  static const int defaultTurnTimer = 30;
  static const int minBuyIn = 100;
  static const int maxBuyIn = 10000;
}
