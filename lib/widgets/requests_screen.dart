import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class RequestsScreen extends StatelessWidget {
  const RequestsScreen({
    super.key, 
    required this.donationId,
    required this.status,
    });

  final String donationId;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Requests')),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('claims')
                .where('donationId', isEqualTo: donationId)
                .snapshots(),
        builder: (context, documentSnapshot) {
          if (documentSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final claims = documentSnapshot.data!.docs;
          if (claims.isEmpty) {
            return const Center(child: Text('Not requested yet.'));
          }
          return ListView.builder(
            itemCount: claims.length,
            itemBuilder: (context, index) {
              final claimData = claims[index].data() as Map<String, dynamic>;

              return FutureBuilder<DocumentSnapshot>(
                future:
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(claimData['recipientId'])
                        .get(),
                builder: (conetxt, documentSnapshot) {
                  if (documentSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final user =
                      documentSnapshot.data!.data() as Map<String, dynamic>;
                  return Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(claimData['recipientName']),
                          subtitle: Text(claimData['reason']),
                          trailing: Text('⭐Trustscore:${user['trustscore']}'),
                          
                        ),
                         (status == 'Pending')
                        ? ElevatedButton(
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('donations')
                                .doc(donationId)
                                .update({
                                  'status': 'RequestAccepted',
                                  'acceptedRecipient' : claimData['recipientId'],
                                });
                                if(!context.mounted) return;
                                Navigator.pop(context);
                          },
                          child: const Text('Accept'),
                        )
                        : const SizedBox.shrink(),


                      ],
                    )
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
