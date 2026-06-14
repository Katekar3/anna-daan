import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:foodrescue/login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _selectedRole = 'Donor';
  String? _emailError;
  String? _passwordError;
  String? _usernameError;
  String? _errorMessage;
  bool _isLoading = false;

  Future<void> _signUp(
    String email,
    String password,
    String username,
    String role,
  ) async {
    bool isValid = true;
    setState(() => _errorMessage = null);
    if (_emailController.text.isEmpty) {
      setState(() => _emailError = 'Email is Required');
      isValid = false;
    } else {
      setState(() => _emailError = null);
    }
    if (_passwordController.text.isEmpty) {
      setState(() => _passwordError = 'Bosdk Bina Password ke Sign up karega thu !!??');
      isValid = false;
    } else {
      setState(() => _passwordError = null);
    }
    if (_usernameController.text.isEmpty) {
      setState(() => _usernameError = 'Username is Required');
      isValid = false;
    } else {
      setState(() => _usernameError = null);
    }
    if (!isValid) return;
    setState(() => _isLoading = true);
    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final uid = userCredential.user!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': username,
        'role': role,
        'email': email,
        'trustscore': 0,
        'meritpoints': 0,
        'verified': false,
      });

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Check your details once again! ';
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sign Up')),
      body: Form(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  label: Text('UserName'),
                  errorText: _usernameError,
                ),
              ),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  label: Text('example@gmail.com'),
                  errorText: _emailError,
                ),
              ),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  label: Text('Password'),
                  errorText: _passwordError,
                ),
              ),
              DropdownButton<String>(
                value: _selectedRole,
                items:
                    ['Donor', 'Recipient'].map((role) {
                      return DropdownMenuItem(value: role, child: Text(role));
                    }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRole = value!;
                  });
                },
              ),
              if (_errorMessage != null) Text(_errorMessage!, style: TextStyle(color: Colors.red),),
              ElevatedButton(
                onPressed:
                    _isLoading
                        ? null
                        : () async {
                          await _signUp(
                            _emailController.text,
                            _passwordController.text,
                            _usernameController.text,
                            _selectedRole!,
                          );
                        },
                child:
                    _isLoading ? CircularProgressIndicator() : Text('Sign UP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
