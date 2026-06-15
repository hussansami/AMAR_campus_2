import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // সাইন-আপ ফাংশন - ডাটাবেসে নাম এবং রোল সেভ করবে
  Future<void> signUp(
    String email,
    String password,
    String name,
    String role,
  ) async {
    try {
      await _supabase.auth.signUp(
        email: email,
        password: password,
        // নাম এবং রোল এখানে পাঠান, ট্রিকার অটোমেটিক এটি ডাটাবেসে সেভ করবে
        data: {'full_name': name, 'role': role},
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // ইউজার ডাটা এবং রোল চেক করার ফাংশন
  Future<Map<String, dynamic>> getUserData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception("No user found");

    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();
    return response as Map<String, dynamic>;
  }

  // লগইন ফাংশন
  Future<void> signIn(String email, String password) async {
    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      throw Exception("Email and password doesn't match");
    }
  }

  // সাইন-আউট ফাংশন
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
