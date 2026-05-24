import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient supabase = Supabase.instance.client;

  // ==========================
  // EMAIL SIGN UP
  // ==========================
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  // ==========================
  // EMAIL SIGN IN
  // ==========================
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // ==========================
  // GOOGLE SIGN IN
  // ==========================
  Future<AuthResponse?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId:
            '504162088081-mipbf50hbe87gh903am729vsgpoo0va1.apps.googleusercontent.com',
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        debugPrint("User cancelled Google Sign-In");
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw Exception("Google ID Token is null");
      }

      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: googleAuth.idToken!,
        accessToken: googleAuth.accessToken,
      );

      return response;
    } catch (e) {
      debugPrint("Google Sign In Error: $e");
      rethrow;
    }
  }

  // ==========================
  // LOGOUT
  // ==========================
  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await supabase.auth.signOut();
  }

  // ==========================
  // RESET PASSWORD
  // ==========================
  Future<void> resetPassword({required String email}) async {
    await Supabase.instance.client.auth.resetPasswordForEmail(
      email,
      redirectTo: 'com.midcworker.app.midcworker://reset-password',
    );
  }

  // ==========================
  // IS PROFILE COMPLETE
  // ✅ Fixed: uses maybeSingle() so it won't crash if
  //    the trigger hasn't inserted the row yet.
  //    Returns false (= go to ProfileSetupScreen) on any error.
  // ==========================
  Future<bool> isProfileComplete() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      final data = await supabase
          .from('profiles')
          .select('is_profile_complete')
          .eq('id', userId)
          .maybeSingle(); // ← won't throw if row doesn't exist yet

      // Row not created yet → brand new user → show profile setup
      if (data == null) return false;

      return data['is_profile_complete'] == true;
    } catch (e) {
      debugPrint('isProfileComplete error: $e');
      return false; // on any error → show profile setup (safe fallback)
    }
  }

  // ==========================
  // MARK PROFILE COMPLETE
  // ==========================
  Future<void> markProfileComplete() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    await supabase
        .from('profiles')
        .update({'is_profile_complete': true}).eq('id', userId);
  }

  // ==========================
  // CURRENT USER
  // ==========================
  User? getCurrentUser() {
    return supabase.auth.currentUser;
  }

  // ==========================
  // CURRENT SESSION
  // ==========================
  Session? getCurrentSession() {
    return supabase.auth.currentSession;
  }
}