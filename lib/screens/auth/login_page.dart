part of '../../app/earth_sweets_app.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.redirectRoute, this.subtitle});

  final String? redirectRoute;
  final String? subtitle;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  bool showPassword = false;
  bool loading = false;
  String? errorMessage;
  bool get isAdminMode => widget.redirectRoute == '/admin';

  @override
  void initState() {
    super.initState();
    phoneController.text = isAdminMode ? 'earthsweet_admin' : '03001234567';
    passwordController.text = 'Admin@123';
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      featureCount: 3,
      child: AuthCard(
        maxWidth: 450,
        title: 'Welcome Back!',
        subtitle: widget.subtitle ?? 'Login to your account to continue',
        children: [
          Label(isAdminMode ? 'Admin Username' : 'Phone Number'),
          const SizedBox(height: 6),
          TextField(
            controller: phoneController,
            keyboardType: isAdminMode
                ? TextInputType.text
                : TextInputType.phone,
            decoration: InputDecoration(
              hintText: isAdminMode
                  ? 'Enter admin username'
                  : 'Enter your phone number',
              prefixIcon: Icon(
                isAdminMode
                    ? Icons.admin_panel_settings_outlined
                    : Icons.phone_outlined,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Label('Password'),
          const SizedBox(height: 6),
          TextField(
            controller: passwordController,
            obscureText: !showPassword,
            decoration: InputDecoration(
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () => setState(() => showPassword = !showPassword),
                icon: const Icon(Icons.visibility_outlined),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Checkbox(value: true, onChanged: (_) {}),
              const Text('Remember me'),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text('Forgot Password?'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (errorMessage != null) ...[
            Text(
              errorMessage!,
              style: const TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: loading ? null : _finishAuth,
              child: loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Login'),
            ),
          ),
          const AuthDivider(),
          SocialButton(
            label: 'Continue with Google',
            mark: 'G',
            onTap: loading ? () {} : _demoAuth,
          ),
          const SizedBox(height: 10),
          SocialButton(
            label: 'Continue with Facebook',
            mark: 'f',
            onTap: loading ? () {} : _demoAuth,
          ),
          const SizedBox(height: 18),
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  "Don't have an account?",
                  style: TextStyle(color: AppColors.muted),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          SignupPage(redirectRoute: widget.redirectRoute),
                    ),
                  ),
                  child: const Text('Sign Up'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _demoAuth() async {
    phoneController.text = isAdminMode ? 'earthsweet_admin' : '03001234567';
    passwordController.text = 'Admin@123';
    await _finishAuth();
  }

  Future<void> _finishAuth() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });
    try {
      if (isAdminMode) {
        final result = await ApiService.adminLogin(
          username: phoneController.text.trim(),
          password: passwordController.text,
        );
        final admin = Map<String, dynamic>.from(result['admin'] as Map);
        AuthSession.signIn(
          authToken: result['token'].toString(),
          userName: admin['full_name'].toString(),
          userPhone: '03167348579',
          id: admin['id'] as int?,
          admin: true,
        );
      } else {
        final result = await ApiService.login(
          phone: phoneController.text.trim(),
          password: passwordController.text,
        );
        final user = Map<String, dynamic>.from(result['customer'] as Map);
        AuthSession.signIn(
          authToken: result['token'].toString(),
          userName: user['full_name'].toString(),
          userPhone: user['phone'].toString(),
          id: user['id'] as int,
        );
      }
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(widget.redirectRoute ?? '/', (route) => false);
    } catch (error) {
      if (mounted) setState(() => errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}
