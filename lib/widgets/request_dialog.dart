import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class RequestDialog extends StatefulWidget {
  const RequestDialog({
    super.key,
    required this.donationId,
    required this.recipientName,
    });
    final String donationId;
    final String recipientName;

  @override
  State<RequestDialog> createState() => _RequestDialogState();
}

class _RequestDialogState extends State<RequestDialog> {
  final TextEditingController _reasonController = TextEditingController();

  String? _reasonError;
  bool _isLoading = false;
  
  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Request Donation'),
      content: TextField(
        controller: _reasonController,
        decoration: InputDecoration(labelText: 'Reason for Request', errorText: _reasonError),
        maxLines: 5,
      ),
      actions: [
        TextButton(
          
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _isLoading? null :() async {
          bool isValid = true;
          if(_reasonController.text.isEmpty){
            setState(() => _reasonError = 'Reason is required');
            isValid = false;
          } else{
            setState(() => _reasonError = null);
          }
          if(!isValid) return;
          setState(() => _isLoading = true);

          try{
            await FirebaseFirestore.instance.collection('claims').add({
            'donationId': widget.donationId,
            'recipientName': widget.recipientName,
            'reason': _reasonController.text,
            'recipientId': FirebaseAuth.instance.currentUser!.uid,
            'requestedAt': DateTime.now(),
          });
          if(!mounted) return;
          Navigator.pop(context);
          }
          
          catch(e){
            print("Error submitting request: $e");
            setState(() => _isLoading = false);
          }
          
        }, child: _isLoading? CircularProgressIndicator(): Text('Submit')),
      ],
    );
  }
}
