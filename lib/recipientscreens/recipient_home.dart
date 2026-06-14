import 'package:flutter/material.dart';
import 'package:foodrescue/recipientscreens/my_requests_screen.dart';
import 'package:foodrescue/recipientscreens/recipient_history_screen.dart';
import 'package:foodrescue/recipientscreens/pending_donations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:foodrescue/auth_wrapper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecipientHome extends StatefulWidget {
  const RecipientHome({super.key});

  @override
  State<RecipientHome> createState() => _RecipientHomeState();
}

class _RecipientHomeState extends State<RecipientHome> {
  String _recipientName = '';
  int _selectedIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchRecipientName();
  }

  void _fetchRecipientName() async {
    try {
      final DocumentSnapshot documentSnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(FirebaseAuth.instance.currentUser!.uid)
              .get();
      if (!mounted) return;
      setState(() {
        _recipientName = documentSnapshot['name'];
      });
    } catch (e) {
      print("Error fetching recipient name: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          [
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('donations')
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Something went wrong.'));
                }
                final donations =
                    snapshot.data!.docs
                        .map(
                          (doc) => {
                            ...doc.data() as Map<String, dynamic>,
                            'donationId': doc.id,
                          },
                        )
                        .toList();
                return PendingDonations(
                  donations:
                      donations
                          .where((donation) => donation['status'] == 'Pending')
                          .toList(),
                  recipientName: _recipientName,
                );
              },
            ),
            MyRequestsScreen(recipientName: _recipientName),
            RecipientHistoryScreen(),
          ][_selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.request_page),
            label: "My Requests",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
        ],
      ),
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AuthWrapper()),
              );
            },
          ),
        ],
        title: Text(["Home", "My Requests", "History"][_selectedIndex]),
      ),
    );
  }
}
