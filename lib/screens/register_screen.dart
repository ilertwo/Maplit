import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/validators.dart';
import '../core/widgets/auth_header.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/widgets/primary_button.dart';
import '../core/widgets/secondary_button.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final ok = await auth.signUp(_name.text, _email.text, _password.text);
    if (ok) {
      await FirebaseAnalytics.instance.logSignUp(signUpMethod: 'email');
      messenger.showSnackBar(const SnackBar(content: Text('Account created')));
      navigator.popUntil((r) => r.isFirst);
    } else {
      messenger.showSnackBar(SnackBar(content: Text(auth.error ?? 'Error')));
    }
  }

  Widget _clearButton(TextEditingController c, bool disabled) => IconButton(
    icon: const Icon(Icons.cancel_outlined, color: Colors.black54),
    onPressed: disabled ? null : c.clear,
  );

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(),
                const SizedBox(height: 32),
                CustomTextField(
                  labelText: 'Name',
                  hintText: 'Enter your name',
                  controller: _name,
                  enabled: !isLoading,
                  validator: (v) => Validators.required(v, 'Name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  labelText: 'Email',
                  hintText: 'you@example.com',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !isLoading,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  labelText: 'Password',
                  hintText: 'At least 6 characters',
                  obscureText: true,
                  controller: _password,
                  enabled: !isLoading,
                  validator: Validators.password,
                  suffixIcon: _clearButton(_password, isLoading),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  labelText: 'Confirm Password',
                  hintText: 'Enter your password again',
                  obscureText: true,
                  controller: _confirm,
                  enabled: !isLoading,
                  validator: Validators.confirm(() => _password.text),
                  suffixIcon: _clearButton(_confirm, isLoading),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: 'Sign up',
                  isLoading: isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  text: 'Log in',
                  onPressed: isLoading ? () {} : () => Navigator.pop(context),
                ),
                const SizedBox(height: 32),
                const Text(
                  'By continuing, you agree to keep your lending history accurate and private.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}