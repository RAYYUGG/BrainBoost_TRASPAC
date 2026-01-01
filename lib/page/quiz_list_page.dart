import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'add_questions_page.dart';
import 'add_quiz_page.dart';

class QuizListPage extends StatelessWidget {
  final String materialId;

  const QuizListPage({super.key, required this.materialId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Quiz'),
        centerTitle: true,
        elevation: 0,
      ),

      // ➕ FLOATING BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddQuizPage(materialId: materialId),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('quizzes')
            .where('material_id', isEqualTo: materialId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return _emptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return _quizCard(
                context,
                quizId: doc.id,
                title: data['title'] ?? 'Tanpa Judul',
                totalQuestions: data['total_questions'] ?? 0,
                timeLimit: data['time_limit'] ?? 0,
                index: index,
              );
            },
          );
        },
      ),
    );
  }

  // ================= UI COMPONENT =================

  Widget _quizCard(
      BuildContext context, {
        required String quizId,
        required String title,
        required int totalQuestions,
        required int timeLimit,
        required int index,
      }) {
    final gradients = [
      const LinearGradient(
        colors: [Color(0xFF2575FC), Color(0xFF6A11CB)],
      ),
      const LinearGradient(
        colors: [Color(0xFF38EF7D), Color(0xFF11998E)],
      ),
      const LinearGradient(
        colors: [Color(0xFFF09819), Color(0xFFFF512F)],
      ),
    ];

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddQuestionPage(
              quizId: quizId,
              totalQuestions: totalQuestions,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: gradients[index % gradients.length],
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // ICON
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.quiz_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),

            // TEXT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Icon(Icons.help_outline,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '$totalQuestions Soal',
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.timer,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '$timeLimit detik',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.quiz_outlined, size: 80, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            'Belum ada quiz',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
