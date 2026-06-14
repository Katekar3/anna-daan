import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:foodrescue/donorscreens/donor_home.dart';
import 'package:foodrescue/signup_screen.dart';
import 'package:foodrescue/recipientscreens/recipient_home.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login(String email, String password) async {
    bool isValid = true;
    setState(() {
      _errorMessage = null;
    });
    if (_emailController.text.isEmpty) {
      setState(() => _emailError = 'Email is Required');
      isValid = false;
    } else {
      setState(() => _emailError = null);
    }

    if (_passwordController.text.isEmpty) {
      setState(() => _passwordError = 'Password is Required');
      isValid = false;
    } else {
      setState(() => _passwordError = null);
    }
    if (!isValid) return;
    setState(() => _isLoading = true);
    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      final uid = userCredential.user!.uid;

      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final role = doc['role'];

      if (role == 'Donor') {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DonorHome()),
        );
      } else {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => RecipientHome()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Login failed. Please check your credentials!';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Center(
        child: Form(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    label: Text('Email'),
                    errorText: _emailError,
                  ),
                  controller: _emailController,
                ),
                TextField(
                  decoration: InputDecoration(
                    label: Text('Password'),
                    errorText: _passwordError,
                  ),
                  controller: _passwordController,
                  obscureText: true,
                ),
                if (_errorMessage != null)
                  Text(_errorMessage!, style: TextStyle(color: Colors.red)),
                ElevatedButton(
                  onPressed:
                      _isLoading
                          ? null
                          : () {
                            _login(
                              _emailController.text,
                              _passwordController.text,
                            );
                          },
                  child:
                      _isLoading ? CircularProgressIndicator() : Text('Login'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => SignupScreen()),
                    );
                  },
                  child: Text('Don\'t have an account? Sign Up'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
