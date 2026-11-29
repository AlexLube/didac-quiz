import 'package:flutter/foundation.dart';

/// Configuración que se inyecta al compilar con --dart-define
/// (ver README y el workflow de GitHub Actions).
class Config {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Dominio ficticio para convertir el alias en el "email" interno de
  /// Supabase Auth. Nunca se envía ningún correo.
  static const playerEmailDomain =
      String.fromEnvironment('PLAYER_EMAIL_DOMAIN', defaultValue: 'players.didaccine.com');

  static const enableGoogleLogin =
      bool.fromEnvironment('ENABLE_GOOGLE_LOGIN', defaultValue: false);
  static const enableAppleLogin =
      bool.fromEnvironment('ENABLE_APPLE_LOGIN', defaultValue: false);
  static const enableEmailLogin =
      bool.fromEnvironment('ENABLE_EMAIL_LOGIN', defaultValue: false);

  /// A dónde vuelve el usuario tras entrar con Google o con el enlace del correo:
  /// en la web, a la misma página; en el móvil, a la app.
  static String get authRedirect =>
      kIsWeb ? '${Uri.base.origin}${Uri.base.path}' : 'com.didacquiz.app://login-callback/';

  static const privacyUrl = String.fromEnvironment('PRIVACY_URL',
      defaultValue: 'https://www.didaccine.com/didac-quiz-privacidad');

  // Redes de DidacCine (botones «Síguenos»).
  static const instagramUrl = 'https://www.instagram.com/didaccine/?utm_source=didacquiz';
  static const facebookUrl = 'https://www.facebook.com/profile.php?id=61584574135461&utm_source=didacquiz';

  // Anuncios: por defecto, los identificadores de PRUEBA de Google.
  static const _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const _testRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const bannerId =
      String.fromEnvironment('ADMOB_BANNER_ID', defaultValue: _testBanner);
  static const interstitialId =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ID', defaultValue: _testInterstitial);
  static const rewardedId =
      String.fromEnvironment('ADMOB_REWARDED_ID', defaultValue: _testRewarded);

  static bool get isConfigured => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Interruptor general de la publicidad. Desactivado por defecto: se activa con la
  /// variable ENABLE_ADS=true del repositorio cuando AdMob y lo fiscal estén listos.
  static const adsEnabled = bool.fromEnvironment('ENABLE_ADS', defaultValue: false);

  static bool get adsSupported =>
      adsEnabled &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
}
