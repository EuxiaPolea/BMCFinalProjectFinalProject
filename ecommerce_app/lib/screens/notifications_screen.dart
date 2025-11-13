import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

const Color kDeepTeal = Color(0xFF00695C);
const Color kTeal = Color(0xFF00897B);
const Color kLightTeal = Color(0xFF4DB6AC);
const Color kAmber = Color(0xFFFFB300);
const Color kLightAmber = Color(0xFFFFE082);
const Color kOffWhite = Color(0xFFFAFAFA);
const Color kRichBlack = Color(0xFF1A1A1A);
const Color kGrey = Color(0xFF424242);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isMarkingRead = false;

  Future<void> _markNotificationsAsRead(List<QueryDocumentSnapshot> docs) async {
    if (_isMarkingRead) return;

    setState(() {
      _isMarkingRead = true;
    });

    try {
      final batch = _firestore.batch();
      final unreadDocs = docs.where((doc) => doc['isRead'] == false).toList();

      for (var doc in unreadDocs) {
        batch.update(doc.reference, {'isRead': true});
      }

      if (unreadDocs.isNotEmpty) {
        await batch.commit();
        print('Marked ${unreadDocs.length} notifications as read');
      }
    } catch (e) {
      print('Error marking notifications as read: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isMarkingRead = false;
        });
      }
    }
  }

  Future<void> _deleteNotification(String docId) async {
    try {
      await _firestore.collection('notifications').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notification deleted'),
          backgroundColor: kTeal,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: kRichBlack,
        elevation: 1,
        actions: [
          if (_isMarkingRead)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
      body: _user == null
          ? _buildNotLoggedInState()
          : StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('notifications')
            .where('userId', isEqualTo: _user!.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }

          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error);
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final docs = snapshot.data!.docs;

          final hasUnread = docs.any((doc) => doc['isRead'] == false);
          if (hasUnread) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _markNotificationsAsRead(docs);
            });
          }

          return _buildNotificationsList(docs);
        },
      ),
    );
  }

  Widget _buildNotLoggedInState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_off, size: 64, color: kGrey),
          const SizedBox(height: 16),
          Text(
            'Please log in to view notifications',
            style: GoogleFonts.poppins(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildErrorState(dynamic error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error loading notifications',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: GoogleFonts.poppins(fontSize: 14, color: kGrey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() {}),
              style: ElevatedButton.styleFrom(backgroundColor: kTeal),
              child: const Text('Try Again', style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 8),
            Text(
              'If this persists, check your Firestore indexes',
              style: GoogleFonts.poppins(fontSize: 12, color: kGrey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 64, color: kGrey),
          SizedBox(height: 16),
          Text(
            'No notifications',
            style: TextStyle(fontSize: 18, color: kGrey),
          ),
          SizedBox(height: 8),
          Text(
            'You\'ll see updates about your orders here',
            style: TextStyle(color: kGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList(List<QueryDocumentSnapshot> docs) {
    return ListView.builder(
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final data = doc.data() as Map<String, dynamic>;
        final timestamp = (data['createdAt'] as Timestamp?);
        final formattedDate = timestamp != null
            ? DateFormat('MMM dd, yyyy - hh:mm a').format(timestamp.toDate())
            : '';

        final bool wasUnread = data['isRead'] == false;

        return Dismissible(
          key: Key(doc.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Notification?'),
                content: const Text('This action cannot be undone.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          },
          onDismissed: (direction) => _deleteNotification(doc.id),
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            color: wasUnread ? kLightTeal.withOpacity(0.2) : null,
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: wasUnread ? kLightTeal : Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  wasUnread ? Icons.notifications_active : Icons.notifications,
                  color: wasUnread ? kTeal : Colors.grey,
                  size: 20,
                ),
              ),
              title: Text(
                data['title'] ?? 'No Title',
                style: TextStyle(
                  fontWeight: wasUnread ? FontWeight.bold : FontWeight.normal,
                  color: wasUnread ? kTeal : kRichBlack,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['body'] ?? ''),
                  const SizedBox(height: 4),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 12,
                      color: kGrey,
                    ),
                  ),
                ],
              ),
              isThreeLine: true,
              onTap: () {
                if (data['orderId'] != null) {
                  print('Order ID: ${data['orderId']}');
                }
              },
            ),
          ),
        );
      },
    );
  }
}