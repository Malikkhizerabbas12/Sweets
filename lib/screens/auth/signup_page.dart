part of '../../app/earth_sweets_app.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key, this.redirectRoute});

  final String? redirectRoute;

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool showPassword = false;
  bool loading = false;
  String? errorMessage;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      featureCount: 4,
      child: AuthCard(
        maxWidth: 720,
        title: 'Create Your Account',
        subtitle: 'Join EarthSweets and start your healthy journey',
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth >= 560;
              final fields = [
                AuthField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  icon: Icons.person_outline_rounded,
                  controller: nameController,
                ),
                AuthField(
                  label: 'Email Address',
                  hint: 'Enter your email',
                  icon: Icons.mail_outline_rounded,
                  controller: emailController,
                ),
                AuthField(
                  label: 'Phone Number',
                  hint: 'Enter your phone number',
                  icon: Icons.phone_outlined,
                  controller: phoneController,
                ),
                AuthField(
                  label: 'Password',
                  hint: 'Create a password',
                  icon: Icons.lock_outline_rounded,
                  controller: passwordController,
                  obscure: !showPassword,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => showPassword = !showPassword),
                    icon: const Icon(Icons.visibility_outlined),
                  ),
                ),
                AuthField(
                  label: 'Confirm Password',
                  hint: 'Confirm your password',
                  icon: Icons.lock_outline_rounded,
                  controller: confirmPasswordController,
                  obscure: true,
                ),
              ];
              if (!twoColumns) {
                return Column(
                  children: fields
                      .map(
                        (field) => Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: field,
                        ),
                      )
                      .toList(),
                );
              }
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: fields[0]),
                      const SizedBox(width: 14),
                      Expanded(child: fields[1]),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(child: fields[2]),
                      const SizedBox(width: 14),
                      Expanded(child: fields[3]),
                    ],
                  ),
                  const SizedBox(height: 15),
                  fields[4],
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(value: true, onChanged: (_) {}),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'I agree to the Terms & Conditions and Privacy Policy',
                  ),
                ),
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
                  : const Text('Create Account'),
            ),
          ),
          const AuthDivider(),
          LayoutBuilder(
            builder: (context, constraints) {
              final google = SocialButton(
                label: 'Sign up with Google',
                mark: 'G',
                onTap: loading ? () {} : _finishAuth,
              );
              final facebook = SocialButton(
                label: 'Sign up with Facebook',
                mark: 'f',
                onTap: loading ? () {} : _finishAuth,
              );
              if (constraints.maxWidth < 520) {
                return Column(
                  children: [google, const SizedBox(height: 10), facebook],
                );
              }
              return Row(
                children: [
                  Expanded(child: google),
                  const SizedBox(width: 12),
                  Expanded(child: facebook),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Already have an account?',
                  style: TextStyle(color: AppColors.muted),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) =>
                          LoginPage(redirectRoute: widget.redirectRoute),
                    ),
                  ),
                  child: const Text('Login'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finishAuth() async {
    if (passwordController.text != confirmPasswordController.text) {
      setState(() => errorMessage = 'Passwords do not match');
      return;
    }
    setState(() {
      loading = true;
      errorMessage = null;
    });
    try {
      final result = await ApiService.signup(
        fullName: nameController.text.trim(),
        email: emailController.text.trim(),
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
