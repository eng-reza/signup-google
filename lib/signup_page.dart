import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart'
    show
        GoogleSignIn,
        GoogleSignInAccount,
        GoogleSignInAuthenticationEventSignIn,
        GoogleSignInAuthenticationEventSignOut;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();

  static Widget _buildTextField({
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: isPassword ? const Icon(Icons.visibility_off) : null,
        filled: true,
        fillColor: const Color(0xFFF5F7F7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _SignUpScreenState extends State<SignUpScreen> {
  GoogleSignInAccount? _user;
  String _error = '';
  @override
  void initState() {
    super.initState();

    final signIn = GoogleSignIn.instance;

    unawaited(
      signIn.initialize().then((_) {
        signIn.authenticationEvents
            .listen((event) {
              setState(() {
                _user = switch (event) {
                  GoogleSignInAuthenticationEventSignIn() => event.user,
                  GoogleSignInAuthenticationEventSignOut() => null,
                };
                _error = '';
              });
            })
            .onError((e) {
              setState(() {
                _error = e.toString();
              });
            });

        // auto login (silent)
        signIn.attemptLightweightAuthentication();
      }),
    );
  }

  Future<void> _signIn() async {
    try {
      final GoogleSignInAccount? account = await GoogleSignIn.instance
          .authenticate();
      if (account != null) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'User ${account.displayName!.toUpperCase()} is logged in succsessfully 👌',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  Future<void> _signOut() async {
    await GoogleSignIn.instance.disconnect();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color(0xFF3E7C78);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),

              /// Illustration
              Image.asset('assets/images/signup.jpg', height: 180),

              const SizedBox(height: 24),

              /// Title
              const Text(
                "Let’s Get Started",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              const Text(
                "create an account to get all features",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 24),

              /// Full name
              SignUpScreen._buildTextField(
                hint: "enter you full name",
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 16),

              /// Email
              SignUpScreen._buildTextField(
                hint: "enter your email",
                icon: Icons.email_outlined,
              ),

              const SizedBox(height: 16),

              /// Password
              SignUpScreen._buildTextField(
                hint: "password",
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              const SizedBox(height: 16),

              /// Confirm password
              SignUpScreen._buildTextField(
                hint: "confirm password",
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              const SizedBox(height: 24),

              /// Sign Up Button
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Sign Up", style: TextStyle(fontSize: 16)),
              ),

              const SizedBox(height: 24),

              /// Divider
              Row(
                children: const [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text("You can Connect with"),
                  ),
                  Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 16),

              /// Google Sign Up
              OutlinedButton.icon(
                onPressed: () {
                  _signIn();
                },
                icon: Image.network(
                  "https://upload.wikimedia.org/wikipedia/commons/0/09/IOS_Google_icon.png",
                  height: 20,
                ),
                label: const Text("Sign Up with Google"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              /// Sign In
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have account? "),
                  GestureDetector(
                    onTap: () {
                      _signIn();
                    },
                    child: Text(
                      "Sign In",
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
