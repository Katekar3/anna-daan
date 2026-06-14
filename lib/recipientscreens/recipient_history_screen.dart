import 'package:flutter/material.dart';
import 'package:foodrescue/widgets/recipient_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RecipientHistoryScreen extends StatelessWidget {
  const RecipientHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('claims')
                .where(
                  'recipientId',
                  isEqualTo: FirebaseAuth.instance.currentUser!.uid,
                )
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final claims = snapshot.data!.docs;
          if (claims.isEmpty) {
            return const Center(child: Text('No claim history found.'));
          }
          return ListView.builder(
            itemCount: claims.length,
            itemBuilder: (context, index) {
              final claimData = claims[index].data() as Map<String, dynamic>;
              return FutureBuilder<DocumentSnapshot>(
                future:
                    FirebaseFirestore.instance
                        .collection('donations')
                        .doc(claimData['donationId'])
                        .get(),
                builder: (context, documentSnapshot) {
                  if (documentSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final donationData =
                      documentSnapshot.data!.data() as Map<String, dynamic>;
                  final status = donationData['status'];
                  if (status != 'Claimed') {
                    return const SizedBox.shrink();
                  }
                  return RecipientCard(
                    recipientName: claimData['recipientName'],
                    donationId: claimData['donationId'],
                    donorName: donationData['donorName'],
                    foodname: donationData['foodname'],
                    quantity: donationData['quantity'],
                    expiry: donationData['expiry'],
                    location: donationData['location'],
                    status: donationData['status'],
                    acceptedrecipientId: donationData['acceptedRecipient'],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
