import 'package:flutter/material.dart';

class ChatBadgeIcon extends StatelessWidget {
  final int unreadCount;

  const ChatBadgeIcon({super.key, this.unreadCount = 0});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Icon(Icons.chat_bubble_outline),
        if (unreadCount > 0)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          )
      ],
    );
  }
}