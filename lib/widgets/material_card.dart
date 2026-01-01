import 'package:flutter/material.dart';

class MaterialCard extends StatelessWidget {
  final String title;
  final int order;
  final bool completed;
  final int xp;
  final String badge;
  final VoidCallback onTap;

  const MaterialCard({
    super.key,
    required this.title,
    required this.order,
    required this.completed,
    required this.xp,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: completed ? Colors.green.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              blurRadius: 10,
              offset: const Offset(0, 4),
              color: Colors.black.withOpacity(0.06),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor:
              completed ? Colors.green : Colors.blue,
              child: Text(
                order.toString(),
                style: const TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      _chip('+$xp XP', Icons.flash_on,
                          Colors.orange),
                      const SizedBox(width: 6),
                      _chip(badge, Icons.emoji_events,
                          Colors.purple),
                    ],
                  ),
                ],
              ),
            ),

            Icon(
              completed
                  ? Icons.check_circle
                  : Icons.lock_outline,
              color: completed ? Colors.green : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text, IconData icon, Color color) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
