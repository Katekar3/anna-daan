import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final TextEditingController _foodnameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  String? _foodnameError;
  String? _locationError;
  String? _quantityError;
  String? _expiryError;
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    _foodnameController.dispose();
    _quantityController.dispose();
    _expiryController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onDonationCreated() async {
    bool isValid = true;
    setState(() => _errorMessage = null);
    if (_locationController.text.isEmpty) {
      setState(() => _locationError = 'Location is required');
      isValid = false;
    } else {
      setState(() => _locationError = null);
    }

    if (_foodnameController.text.isEmpty) {
      setState(() => _foodnameError = 'Food name is required');
      isValid = false;
    } else {
      setState(() => _foodnameError = null);
    }

    if (_expiryController.text.isEmpty) {
      setState(() => _expiryError = 'Expiry is required');
      isValid = false;
    } else {
      setState(() => _expiryError = null);
    }

    if (_quantityController.text.isEmpty) {
      setState(() => _quantityError = 'Quantity is required');
      isValid = false;
    } else {
      setState(() => _quantityError = null);
    }
    if (!isValid) return;
    setState(() => _isLoading = true);

    try {
      final DocumentSnapshot documentSnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(FirebaseAuth.instance.currentUser!.uid)
              .get();

      await FirebaseFirestore.instance.collection('donations').add({
        'foodname': _foodnameController.text,
        'quantity': _quantityController.text,
        'expiry': _expiryController.text,
        'location': _locationController.text,
        'status': 'Pending',
        'donorId': FirebaseAuth.instance.currentUser!.uid,
        'createdAt': DateTime.now(),
        'donorName': documentSnapshot['name'],
      });

      _foodnameController.clear();
      _quantityController.clear();
      _expiryController.clear();
      _locationController.clear();

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = 'Error adding the Donation.\n Please try again with proper details';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _foodnameController,
                  decoration: InputDecoration(
                    labelText: "Food Name",
                    errorText: _foodnameError,
                  ),
                ),
                TextField(
                  controller: _quantityController,
                  decoration: InputDecoration(
                    labelText: "Quantity",
                    errorText: _quantityError,
                  ),
                ),
                TextField(
                  controller: _expiryController,
                  decoration: InputDecoration(
                    labelText: "Expiry",
                    errorText: _expiryError,
                  ),
                ),
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: "Location",
                    errorText: _locationError,
                  ),
                ),
                if (_errorMessage != null) Text(_errorMessage!, style: TextStyle(color: Colors.red)),
                ElevatedButton(
                  onPressed:
                      _isLoading
                          ? null
                          : () {
                            _onDonationCreated();
                          },
                  child:
                      _isLoading ? CircularProgressIndicator() : Text('Submit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
