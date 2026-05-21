part of '../app/earth_sweets_app.dart';

class AuthSession {
  static bool isSignedIn = false;
  static String? token;
  static String? name;
  static String? phone;
  static int? userId;
  static bool isAdmin = false;

  static void signIn({
    required String authToken,
    required String userName,
    required String userPhone,
    int? id,
    bool admin = false,
  }) {
    isSignedIn = true;
    token = authToken;
    name = userName;
    phone = userPhone;
    userId = id;
    isAdmin = admin;
  }

  static void signOut() {
    isSignedIn = false;
    token = null;
    name = null;
    phone = null;
    userId = null;
    isAdmin = false;
  }
}

class AdminGate extends StatelessWidget {
  const AdminGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (AuthSession.isSignedIn && AuthSession.isAdmin) {
      return const AdminPage();
    }

    return const LoginPage(
      redirectRoute: '/admin',
      subtitle: 'Login or create an account to open the admin dashboard',
    );
  }
}
