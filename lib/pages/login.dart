// lib/pages/login_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kashly/pages/register_page.dart';
import 'package:kashly/pages/forgot_password_page.dart';
import 'package:kashly/widgets/styled_form_field.dart';
import 'package:kashly/constants/colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController   = TextEditingController();
  bool _isLoading = false;

  /// Determine whether the input looks like an email address.
  bool _looksLikeEmail(String input) {
    return input.contains('@');
  }

  Future<void> _signIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final identifier = _identifierController.text.trim();
    final password   = _passwordController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      String emailToUse = identifier;

      if (!_looksLikeEmail(identifier)) {
        // Treat `identifier` as a username. Look up the user’s email in Firestore.
        final querySnap = await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: identifier)
            .limit(1)
            .get();

        if (querySnap.docs.isEmpty) {
          throw FirebaseAuthException(
            code: 'user-not-found',
            message: 'No account found for that username.',
          );
        }
        emailToUse = querySnap.docs.first.data()['email'] as String;
      }

      // Now sign in with the resolved email + password.
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: emailToUse, password: password);

      // If successful, navigate to main dashboard
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/mainDashboard');
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Login error: ${e.message}';
      if (e.code == 'user-not-found') {
        message = 'No account found for that username/email.';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        constraints: BoxConstraints(maxHeight: screenHeight),
        color: kBackgroundColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 17),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                _buildLogo(),
                const SizedBox(height: 20),
                _buildIdentifierField(),
                _buildPasswordField(),
                _buildForgotPasswordButton(),
                _buildLoginButton(),
                const SizedBox(height: 10),
                _buildSignupLink(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return SizedBox(
      height: 200,
      child: Image.asset('lib/pics/kashly_logo.png'),
    );
  }

  /// This field now accepts “username or email”.
  Widget _buildIdentifierField() {
    return StyledFormField(
      controller: _identifierController,
      label: 'Username or Email',
      icon: Icons.person,
      maxLength: 50,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your username or email';
        }
        if (!_looksLikeEmail(value) && value.length < 4) {
          return 'Username must be at least 4 characters';
        }
        // If it looks like an email, you could add a basic regex check here:
        if (_looksLikeEmail(value)) {
          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
          if (!emailRegex.hasMatch(value)) {
            return 'Enter a valid email address';
          }
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return StyledFormField(
      controller: _passwordController,
      label: 'Password',
      icon: Icons.lock,
      obscureText: true,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Password can\'t be empty';
        }
        if (value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        return null;
      },
    );
  }

  Widget _buildForgotPasswordButton() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: TextButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
          );
        },
        child: const Text(
          'Forgot password?',
          style: TextStyle(color: Colors.black, fontStyle: FontStyle.italic),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 108, 59, 22),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      ),
      onPressed: _isLoading ? null : _signIn,
      child: _isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
          : const Text('Log in', style: TextStyle(color: Colors.white)),
    );
  }

  Widget _buildSignupLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Don't have an account? "),
        TextButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RegisterPage()),
            );
          },
          child: const Text(
            'Sign up',
            style: TextStyle(color: Colors.black, fontStyle: FontStyle.italic),
          ),
        ),
      ],
    );
  }
}
