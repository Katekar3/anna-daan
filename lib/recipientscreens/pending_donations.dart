import 'package:flutter/material.dart';
import 'package:foodrescue/widgets/recipient_card.dart';

class PendingDonations extends StatelessWidget {
  const PendingDonations({
    super.key, 
    required this.donations,
    required this.recipientName,  
    });

  final List<Map<String, dynamic>> donations;
  final String recipientName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        itemCount: donations.length,
        itemBuilder: (context, index) {
          return RecipientCard( 
            recipientName: recipientName,
            donationId: donations[index]['donationId'],
            donorName: donations[index]['donorName'],
            foodname: donations[index]['foodname'],
            quantity: donations[index]['quantity'],
            expiry: donations[index]['expiry'],
            location: donations[index]['location'],
            status: donations[index]['status'],
            acceptedrecipientId: donations[index]['acceptedRecipient'],
          );
        },
      ),
    );
  }
}
