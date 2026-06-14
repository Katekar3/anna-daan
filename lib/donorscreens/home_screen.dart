import 'package:flutter/material.dart';
import '../widgets/donation_card.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({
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
            quantity: donations[index]['quantity'],
            expiry: donations[index]['expiry'],
            location: donations[index]['location'],
            status: donations[index]['status'],
            donationId: donations[index]['donationId'],
          );
        },
      ),
    );
  }
}
