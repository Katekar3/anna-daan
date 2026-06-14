import 'package:flutter/material.dart';
import 'package:foodrescue/widgets/request_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RecipientCard extends StatelessWidget {
  const RecipientCard({
    super.key,
    required this.foodname,
    required this.quantity,
    required this.expiry,
    required this.location,
    required this.status,
    required this.donorName,
    required this.donationId,
    required this.recipientName,
    required this.acceptedrecipientId,
  });

  final String foodname;
  final String quantity;
  final String expiry;
  final String location;
  final String status;
  final String donorName;
  final dynamic donationId;
  final String recipientName;
  final String? acceptedrecipientId;

  void _claimDonation() async {
    await FirebaseFirestore.instance
        .collection('donations')
        .doc(donationId)
        .update({'status': 'Claimed', 'claimedAt': DateTime.now()});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 400,
      child: Card(
        child: Column(
          children: [
            ListTile(
              title: Text(donorName.toUpperCase()),
              leading: Icon(Icons.person),
            ),
            ListTile(title: Text(foodname), leading: Icon(Icons.restaurant)),
            ListTile(title: Text(quantity), leading: Icon(Icons.scale)),
            ListTile(title: Text(expiry), leading: Icon(Icons.lock_clock)),
            ListTile(title: Text(location), leading: Icon(Icons.location_pin)),
            ListTile(
              title: Text(status),
              leading: Icon(Icons.watch_later_outlined),
            ),

            ///Hey Listen Here we are using the Ternary operator to check the status of the donation and show the appropriate button.
            ///If the status is 'Pending', we show the 'Request' button, if the status is 'RequestAccepted', we show the 'Claim' button,
            /// otherwise we show nothing.
            status == 'Pending'
                ? StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance
                          .collection('claims')
                          .where('donationId', isEqualTo: donationId)
                          .where('recipientId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
                          .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    }
                    if (snapshot.data!.docs.isEmpty) {
                      return ElevatedButton(
                        child: Text('Request'),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder:
                                (context) => RequestDialog(
                                  donationId: donationId,
                                  recipientName: recipientName,
                                ),
                          );
                        },
                      );
                    } else {
                      return ElevatedButton(
                        onPressed: null,
                        child: Text('Requested'),
                      );
                    }
                  },
                )
                : status == 'RequestAccepted' &&
                    acceptedrecipientId ==
                        FirebaseAuth.instance.currentUser!.uid
                ? ElevatedButton(
                  onPressed: _claimDonation,
                  child: Text('Claim'),
                )
                : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
