import 'package:flutter/material.dart';
import 'package:foodrescue/widgets/requests_screen.dart';

class DonationCard extends StatelessWidget {
  final String foodname;
  final String quantity;
  final String expiry;
  final String status;
  final String location;
  final String donationId;

  const DonationCard({
    super.key,
    required this.foodname,
    required this.quantity,
    required this.expiry,
    required this.status,
    required this.location,
    required this.donationId,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 500,
      child: Card(
        child: Column(
          children: [
            ListTile(title: Text(foodname), leading: Icon(Icons.restaurant)),
            ListTile(title: Text(quantity), leading: Icon(Icons.scale)),
            ListTile(title: Text(expiry), leading: Icon(Icons.lock_clock)),
            ListTile(title: Text(location),leading: Icon(Icons.location_city),),
            ListTile(title: Text(status), leading: Icon(Icons.pending)),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => RequestsScreen(
                          donationId: donationId,
                          status: status,
                        ),
                  ),
                );
              },
              child: Text('Show Requests'),
            ),
          ],
        ),
      ),
    );
  }
}
