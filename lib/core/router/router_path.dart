// ignore_for_file: non_constant_identifier_names, constant_identifier_names

class RouterPath {
  static const String SPLASH_PAGE = '/';

  //* auth_routes
  static const String LOGIN_PAGE = '/login';
  static const String FORGOT_PASSWORD_PAGE = '/forgot_password';

  //* home_routes (shell banking: 4 pestañas)
  static const String HOME_PAGE = '/home';
  static const String WALLET_PAGE = '/wallet';
  static const String STATS_PAGE = '/stats';
  static const String PROFILE_PAGE = '/profile';

  //* home_routes (secundarias)
  static const String SEND_MONEY_PAGE = '/send_money';
  static const String ADD_CARD_PAGE = '/add_card';
  static const String USSD_PAGE = '/ussd';

  //* settings_routes
  static const String SETTINGS_PAGE = '/settings';
  static const String CHANGE_PASSWORD_PAGE = '/change_password';
  static const String REPORT_PAGE = '/report';
  static const String EDIT_PROFILE_PAGE = '/edit_profile';
}
