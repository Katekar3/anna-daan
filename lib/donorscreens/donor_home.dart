import 'package:flutter/material.dart';
import 'package:foodrescue/donorscreens/home_screen.dart';
import 'package:foodrescue/donorscreens/history_screen.dart';
import 'package:foodrescue/donorscreens/create_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:foodrescue/auth_wrapper.dart';

class DonorHome extends StatefulWidget {
  const DonorHome({super.key});

  @override
  State<DonorHome> createState() => _DonorHomeState();
}

class _DonorHomeState extends State<DonorHome> {
  int _selectedIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const SizedBox();
    }

    return Scaffold(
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
        title: Text(
          ["HomeScreen", "Create Donation", "History"][_selectedIndex],
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('donations')
                .where('donorId', isEqualTo: user.uid)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Something went wrong'));
          }
          
          final donations =
              snapshot.data!.docs
                  .map((doc) => {
                    ...doc.data() as Map<String, dynamic>, 
                    'donationId': doc.id
                  })
                  .toList();

          return [
            HomeScreen(
              donations:
                  donations
                      .where((donation) => donation['status'] != 'Claimed')
                      .toList(),
            ),
            CreateScreen(),
            HistoryScreen(
              donations:
                  donations
                      .where((donation) => donation['status'] == 'Claimed')
                      .toList(),
            ),
          ][_selectedIndex];
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: "Create",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
        ],
      ),
    );
  }
}
