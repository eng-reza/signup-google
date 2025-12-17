import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleLoginPage extends StatefulWidget {
  const GoogleLoginPage({super.key});

  @override
  State<GoogleLoginPage> createState() => _GoogleLoginPageState();
}

class _GoogleLoginPageState extends State<GoogleLoginPage> {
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
      final bool isLoginedIn =
          await GoogleSignIn.instance.authenticate() as bool;
      if (isLoginedIn == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User $_user is logged in succsesfully')),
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
    return Scaffold(
      appBar: AppBar(title: const Text('Google Login')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_user == null) ...[
              const Text('وارد نشده‌اید'),
              ElevatedButton(
                onPressed: _signIn,
                child: const Text('ورود با گوگل'),
              ),
            ] else ...[
              CircleAvatar(
                backgroundImage: NetworkImage(_user!.photoUrl ?? ''),
                radius: 30,
              ),
              const SizedBox(height: 8),
              Text(_user!.displayName ?? ''),
              Text(_user!.email),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _signOut, child: const Text('خروج')),
            ],
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}
