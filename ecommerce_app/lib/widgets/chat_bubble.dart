import 'package:flutter/material.dart';

const Color kDeepTeal = Color(0xFF00695C);
const Color kTeal = Color(0xFF00897B);
const Color kLightTeal = Color(0xFF4DB6AC);
const Color kAmber = Color(0xFFFFB300);
const Color kLightAmber = Color(0xFFFFE082);
const Color kOffWhite = Color(0xFFFAFAFA);
const Color kRichBlack = Color(0xFF1A1A1A);
const Color kGrey = Color(0xFF424242);

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isCurrentUser;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(
          color: isCurrentUser ? kTeal : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isCurrentUser ? Colors.white : kRichBlack,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}