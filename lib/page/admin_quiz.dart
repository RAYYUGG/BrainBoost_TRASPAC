import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminQuizStatsPage extends StatefulWidget {
  const AdminQuizStatsPage({super.key});

  @override
  State<AdminQuizStatsPage> createState() => _AdminQuizStatsPageState();
}

class _AdminQuizStatsPageState extends State<AdminQuizStatsPage> {
  Map<String, String> quizNames = {};

  @override
  void initState() {
    super.initState();
    _loadQuizNames();
  }

  Future<void> _loadQuizNames() async {
    final snapshot = await FirebaseFirestore.instance.collection('quizzes').get();
    final Map<String, String> map = {};
    for (var doc in snapshot.docs) {
      map[doc.id] = doc['title'] ?? doc.id;
    }
    setState(() {
      quizNames = map;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Statistik Quiz User"),
        backgroundColor: Colors.deepPurple,
      ),
      backgroundColor: const Color(0xFFF6F4FF),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = userSnapshot.data!.docs;

          if (users.isEmpty) {
            return const Center(child: Text('Belum ada user'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final uid = user.id;
              final userName = user['name'] ?? 'User';
              final totalXp = user['xp'] ?? 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: ExpansionTile(
                  tilePadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  backgroundColor: Colors.deepPurple.shade50,
                  collapsedBackgroundColor: Colors.white,
                  title: Text(
                    userName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text("Total XP: $totalXp"),
                  children: [
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('quiz_results')
                          .doc(uid)
                          .collection('results')
                          .orderBy('createdAt', descending: true)
                          .snapshots(),
                      builder: (context, quizSnapshot) {
                        if (!quizSnapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(),
                          );
                        }

                        final results = quizSnapshot.data!.docs;

                        if (results.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Belum mengerjakan quiz'),
                          );
                        }

                        return Column(
                          children: List.generate(results.length, (i) {
                            final r = results[i];
                            final score = r['score'] ?? 0;
                            final total = r['total'] ?? 0;
                            final percentage = total == 0
                                ? 0
                                : (score / total * 100).toInt();
                            final xp = r['xpEarned'] ?? 0;
                            final date = r['createdAt'] != null
                                ? (r['createdAt'] as Timestamp).toDate()
                                : DateTime.now();

                            final quizId = r['quizId'] ?? '';
                            final quizName = quizNames[quizId] ?? quizId;

                            // Gradasi untuk card
                            final colors = [
                              const LinearGradient(
                                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                              ),
                              const LinearGradient(
                                colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                              ),
                              const LinearGradient(
                                colors: [Color(0xFFFF512F), Color(0xFFF09819)],
                              ),
                            ];

                            return Container(
                              margin: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 16),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: colors[i % colors.length],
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
                                      Icons.quiz,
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
                                          quizName,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "Score: $score/$total ($percentage%)\nXP: $xp\nTanggal: ${date.day}/${date.month}/${date.year}",
                                          style: TextStyle(
                                              color: Colors.white.withOpacity(0.9),
                                              fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        );
                      },
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
