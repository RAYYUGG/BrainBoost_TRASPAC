import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:brainboost_new/widgets/stat_card.dart';
import 'login.dart';
import 'material_list_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

IconData getSubjectIcon(String iconName) {
  switch (iconName) {
    case 'calculate':
      return Icons.calculate;
    case 'science':
      return Icons.science;
    case 'book':
      return Icons.menu_book;
    case 'history':
      return Icons.history_edu;
    case 'language':
      return Icons.translate;
    default:
      return Icons.book;
  }
}

class _DashboardPageState extends State<DashboardPage> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      /// ===== LOGOUT =====
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                    (_) => false,
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(user),
              const SizedBox(height: 24),
              _buildSearch(),
              const SizedBox(height: 24),
              const Text(
                'Mata Pelajaran',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildSubjectGrid(user),
            ],
          ),
        ),
      ),
    );
  }

  /// ===== HEADER =====
  Widget _buildHeader(User? user) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .snapshots(),
      builder: (context, snap) {
        int xp = 0;
        if (snap.hasData && snap.data!.exists) {
          xp = (snap.data!.data() as Map<String, dynamic>)['xp'] ?? 0;
        }

        if (!snap.hasData || snap.data == null) {
          return const CircularProgressIndicator();
        }

        final docData = snap.data!.data();
        final data = docData != null ? docData as Map<String, dynamic> : {};
        final userName = data['name'] ?? user.displayName ?? 'User';

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4FACFE), Color(0xFF00F2FE)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Selamat Datang 👋',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 4),
              Text(
                userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.yellow),
                  const SizedBox(width: 6),
                  Text(
                    '$xp XP',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// ===== SEARCH =====
  Widget _buildSearch() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Cari mata pelajaran...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: (v) => setState(() => searchQuery = v.toLowerCase()),
    );
  }

  /// ===== SUBJECT GRID =====
  /// ===== SUBJECT GRID =====
  Widget _buildSubjectGrid(User? user) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('subjects').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Filter berdasarkan search query
        final subjects = snapshot.data!.docs.where((doc) {
          final name = doc['name'].toString().toLowerCase();
          return name.contains(searchQuery);
        }).toList();

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: subjects.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final subject = subjects[index];
            final data = subject.data() as Map<String, dynamic>;

            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('user_progress')
                  .doc(user!.uid)
                  .collection('subjects')
                  .doc(subject.id)
                  .snapshots(),
              builder: (context, progressSnap) {
                double progress = 0;

                if (progressSnap.hasData && progressSnap.data!.exists) {
                  final p = progressSnap.data!.data() as Map<String, dynamic>;

                  final totalMaterial = p['total_material'] ?? 0;
                  final totalQuiz = p['total_quiz'] ?? 0;

                  final doneMaterial = p['completed_material'] ?? 0;
                  final doneQuiz = p['completed_quiz'] ?? 0;

                  final total = totalMaterial + totalQuiz;
                  final done = doneMaterial + doneQuiz;

                  if (total > 0) {
                    progress = done / total;
                  }

                  progress = progress.clamp(0.0, 1.0);
                }

                return SubjectCard(
                  title: data['name'],
                  icon: getSubjectIcon(data['icon_url']),
                  progress: progress,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MaterialListPage(
                          subjectId: subject.id,
                          subjectName: data['name'],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

}
