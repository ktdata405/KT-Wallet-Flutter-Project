import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../config/app_config.dart';

class GoogleAuthService {
  GoogleAuthService._();
  static final instance = GoogleAuthService._();
  final GoogleSignIn _signIn = GoogleSignIn(
    scopes: AppConfig.scopes,
    serverClientId: kIsWeb ? null : (AppConfig.oauthServerClientId.isEmpty ? null : AppConfig.oauthServerClientId),
  );

  Future<GoogleSignInAccount?> signIn() => _signIn.signIn();
  Future<GoogleSignInAccount?> get currentUser async => _signIn.currentUser;
  Future<void> signOut() => _signIn.signOut();

  Future<String> accessToken() async {
    final user = _signIn.currentUser ?? await signIn();
    if (user == null) throw Exception('Google sign-in was cancelled.');
    final auth = await user.authentication;
    final token = auth.accessToken;
    if (token == null) throw Exception('Google did not return an access token. Check OAuth configuration.');
    return token;
  }
}
