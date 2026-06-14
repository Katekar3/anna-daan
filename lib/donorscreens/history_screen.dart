import 'package:flutter/material.dart';
import 'package:foodrescue/widgets/donation_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.donations,
    });

  final List<Map<String, dynamic>> donations;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        itemCount: donations.length,
        itemBuilder: (context, index) {
          return DonationCard(
            foodname: donations[index]['foodname'],
            expiry: donations[index]['expiry'],
            quantity: donations[index]['quantity'],
            status: donations[index]['status'],
            location: donations[index]['location'],
            donationId: donations[index]['donationId'],
          );
        },
      ),
    );
  }
}


