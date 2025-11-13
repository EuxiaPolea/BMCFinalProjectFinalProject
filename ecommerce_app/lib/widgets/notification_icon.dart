import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/notifications_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const Color kDeepTeal = Color(0xFF00695C);
const Color kTeal = Color(0xFF00897B);
const Color kLightTeal = Color(0xFF4DB6AC);
const Color kAmber = Color(0xFFFFB300);
const Color kLightAmber = Color(0xFFFFE082);
const Color kOffWhite = Color(0xFFFAFAFA);
const Color kRichBlack = Color(0xFF1A1A1A);
const Color kGrey = Color(0xFF424242);

class NotificationIcon extends StatelessWidget {
  const NotificationIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const SizedBox();
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: user.uid)
          .where('isRead', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          print('Notification stream error: ${snapshot.error}');
          return IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications (Error)',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: null,
          );
        }

        final unreadCount = snapshot.data?.docs.length ?? 0;

        return Badge(
          isLabelVisible: unreadCount > 0,
          backgroundColor: kAmber,
          textColor: kRichBlack,
          label: unreadCount > 9
              ? const Text('9+')
              : Text(unreadCount.toString()),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}