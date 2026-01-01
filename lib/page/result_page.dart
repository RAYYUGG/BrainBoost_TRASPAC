import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResultPage extends StatefulWidget {
  final String subjectId;
  final String materialId;
  final String quizId;
  final int score;
  final int total;

  const ResultPage({
    super.key,
    required this.subjectId,
    required this.materialId,
    required this.quizId,
    required this.score,
    required this.total,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  late double percentage;
  late int xpEarned;

  @override
  void initState() {
    super.initState();
    percentage = widget.total == 0
        ? 0
        : widget.score / widget.total;

    percentage = percentage.clamp(0.0, 1.0);
    xpEarned = (percentage * 50).toInt();

    saveResult();
  }

  Future<void> saveResult() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final resultRef = FirebaseFirestore.instance
        .collection('quiz_results')
        .doc(uid)
        .collection('results');

    await resultRef.add({
      'userId': uid, // ✅ FIELD USER ID
      'subjectId': widget.subjectId,
      'materialId': widget.materialId,
      'quizId': widget.quizId,
      'score': widget.score,
      'total': widget.total,
      'percentage': percentage,
      'xpEarned': xpEarned,
      'createdAt': FieldValue.serverTimestamp(),
    });

    FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({
      'xp': FieldValue.increment(xpEarned),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Luar Biasa 🎉',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 24),

            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: percentage),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 10,
                        backgroundColor: Colors.grey.shade300,
                        valueColor:
                        const AlwaysStoppedAnimation(Colors.green),
                      ),
                    ),
                    Text(
                      '${(value * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            Text(
              '+$xpEarned XP',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali ke Materi'),
            ),
          ],
        ),
      ),
    );
  }
}
