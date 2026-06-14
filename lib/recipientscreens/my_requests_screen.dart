import 'package:flutter/material.dart';
import 'package:foodrescue/widgets/recipient_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key, required this.recipientName});
  final String recipientName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('donations')
                .where(
                  'acceptedRecipient',
                  isEqualTo: FirebaseAuth.instance.currentUser!.uid,
                )
                .where('status', isEqualTo: 'RequestAccepted')
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final donations = snapshot.data!.docs;
          return ListView.builder(
            itemCount: donations.length,
            itemBuilder: (context, index) {
              final donationData =
                  donations[index].data() as Map<String, dynamic>;

              return RecipientCard(
                foodname: donationData['foodname'],
                quantity: donationData['quantity'],
                expiry: donationData['expiry'],
                location: donationData['location'],
                status: donationData['status'],
                donorName: donationData['donorName'],
                donationId: donations[index].id,
                recipientName: recipientName,
                acceptedrecipientId: donationData['acceptedRecipient'],
              );
            },
          );
        },
      ),
    );
  }
}
