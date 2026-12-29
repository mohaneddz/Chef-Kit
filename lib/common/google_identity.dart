import 'package:google_sign_in/google_sign_in.dart';

/// The web OAuth client that Supabase checks the token against. It is public.
/// An empty GOOGLE_WEB_CLIENT_ID define hides the button.
const googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue:
      '823860022392-2kiulhl8l75gj5uovflhpb4a6h0kddt2.apps.googleusercontent.com',
);

Future<void>? _initialized;

/// Returns null when the user closes the account picker.
Future<String?> requestGoogleIdToken() async {
  await (_initialized ??= GoogleSignIn.instance.initialize(
    serverClientId: googleWebClientId,
  ));
  try {
    final account = await GoogleSignIn.instance.authenticate();
    return account.authentication.idToken;
  } on GoogleSignInException catch (e) {
    if (e.code == GoogleSignInExceptionCode.canceled) return null;
    rethrow;
  }
}
