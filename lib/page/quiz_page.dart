import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'result_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuizQuestionPage extends StatefulWidget {
  final String subjectId;
  final String materialId;
  final String quizId;

  const QuizQuestionPage({
    super.key,
    required this.subjectId,
    required this.materialId,
    required this.quizId,
  });

  @override
  State<QuizQuestionPage> createState() => _QuizQuestionPageState();
}

class _QuizQuestionPageState extends State<QuizQuestionPage> {
  int currentIndex = 0;
  int score = 0;
  int? selectedIndex;
  bool answered = false;
  int totalScore = 0; // total skor maksimal

  Future<void> _saveQuizProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;

    final userProgressRef =
    firestore.collection('user_progress').doc(user.uid);

    final subjectRef =
    userProgressRef.collection('subjects').doc(widget.subjectId);

    final quizRef = userProgressRef.collection('quizzes').doc(widget.quizId);

    final batch = firestore.batch();

    /// detail quiz
    batch.set(
      quizRef,
      {
        'subject_id': widget.subjectId,
        'material_id': widget.materialId,
        'score': score,
        'total': totalScore,
        'completed_at': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    /// progress subject
    batch.set(
      subjectRef,
      {
        'completed_quiz': FieldValue.increment(1),
        'updated_at': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    await batch.commit();
  }

  void nextQuestion(List<QueryDocumentSnapshot> questions) async {
    if (currentIndex + 1 >= questions.length) {
      await _saveQuizProgress();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(
            subjectId: widget.subjectId,
            materialId: widget.materialId,
            quizId: widget.quizId,
            score: score,
            total: totalScore, // total skor maksimal
          ),
        ),
      );
    } else {
      setState(() {
        currentIndex++;
        selectedIndex = null;
        answered = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FF),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('quizzes')
              .doc(widget.quizId)
              .collection('questions')
              .orderBy('order')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final questions = snapshot.data!.docs;

            if (questions.isEmpty) {
              return const Center(child: Text('Soal belum tersedia'));
            }

            // hitung total skor maksimal hanya sekali
            totalScore = questions.fold<int>(
              0,
                  (sum, q) => sum + ((q['score'] as num?)?.toInt() ?? 10),
            );

            final q = questions[currentIndex];
            final List options = q['options'];
            final int correctIndex = q['correct_index'];
            final String explanation = q['explain'] ?? '';
            final int questionScore = (q['score'] as num?)?.toInt() ?? 10;

            return Column(
              children: [
                /// HEADER
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(
                        'Soal ${currentIndex + 1}/${questions.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 120,
                        child: LinearProgressIndicator(
                          value: (currentIndex + 1) / questions.length,
                          minHeight: 8,
                        ),
                      )
                    ],
                  ),
                ),

                /// QUESTION
                Card(
                  margin: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      q['question'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                /// OPTIONS
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      Color bg = Colors.white;

                      if (answered) {
                        if (index == correctIndex) {
                          bg = Colors.green.shade200;
                        } else if (index == selectedIndex) {
                          bg = Colors.red.shade200;
                        }
                      } else if (index == selectedIndex) {
                        bg = Colors.deepPurple.shade100;
                      }

                      return GestureDetector(
                        onTap: answered
                            ? null
                            : () {
                          setState(() {
                            selectedIndex = index;
                            answered = true;

                            // Tambahkan skor jika jawaban benar
                            if (index == correctIndex) {
                              score += questionScore;
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(options[index]),
                        ),
                      );
                    },
                  ),
                ),

                /// PEMBAHASAN
                if (answered)
                  Container(
                    margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selectedIndex == correctIndex
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          selectedIndex == correctIndex
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: selectedIndex == correctIndex
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            explanation,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),

                /// NEXT BUTTON
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: answered
                        ? () => nextQuestion(questions)
                        : null,
                    child: const Text('Lanjut'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
