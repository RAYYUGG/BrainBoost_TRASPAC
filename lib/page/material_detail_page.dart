import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:brainboost_new/widgets/material_progress_services.dart';
import 'quiz_page.dart';
import 'flashcard_page.dart'; // pastikan path sesuai

class MaterialDetailPage extends StatefulWidget {
  final String subjectId;
  final String materialId;
  final String title;
  final String contentUrl;
  final String contentType;
  final String description;
  final bool hasQuiz;
  final int xp;
  final String badge;

  const MaterialDetailPage({
    super.key,
    required this.subjectId,
    required this.materialId,
    required this.title,
    required this.contentUrl,
    required this.contentType,
    required this.description,
    required this.hasQuiz,
    required this.xp,
    required this.badge,
  });

  @override
  State<MaterialDetailPage> createState() => _MaterialDetailPageState();
}

class _MaterialDetailPageState extends State<MaterialDetailPage>
    with SingleTickerProviderStateMixin {
  double _progress = 0;
  bool _showPlayer = false;
  bool _completed = false;

  late AnimationController _xpAnimController;

  @override
  void initState() {
    super.initState();
    _xpAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _loadUserProgress();
  }

  @override
  void dispose() {
    _xpAnimController.dispose();
    super.dispose();
  }

  /// =========================
  /// LOAD USER PROGRESS
  /// =========================
  Future<void> _loadUserProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('user_progress')
        .doc(user.uid)
        .collection('materials')
        .doc(widget.materialId)
        .get();

    if (doc.exists && doc.data()?['completed'] == true) {
      setState(() => _completed = true);
    }
  }

  /// =========================
  /// YOUTUBE THUMBNAIL
  /// =========================
  String get thumbnailUrl {
    try {
      final uri = Uri.parse(widget.contentUrl);

      if (uri.host.contains('youtu.be')) {
        return 'https://img.youtube.com/vi/${uri.pathSegments.first}/0.jpg';
      }

      if (uri.queryParameters.containsKey('v')) {
        return 'https://img.youtube.com/vi/${uri.queryParameters['v']}/0.jpg';
      }

      if (uri.pathSegments.contains('embed')) {
        return 'https://img.youtube.com/vi/${uri.pathSegments.last}/0.jpg';
      }
    } catch (_) {}

    return 'https://via.placeholder.com/1280x720.png?text=No+Preview';
  }

  /// =========================
  /// COMPLETE MATERIAL (XP)
  /// =========================
  Future<void> _completeMaterial() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await MaterialProgressService.completeMaterial(
      userId: user.uid,
      materialId: widget.materialId,
      xp: widget.xp,
      badge: widget.badge,
    );

    await FirebaseFirestore.instance
        .collection('user_progress')
        .doc(user.uid)
        .collection('materials')
        .doc(widget.materialId)
        .set({
      'subjectId': widget.subjectId,
      'completed': true,
      'completedAt': FieldValue.serverTimestamp(),
      'xp': widget.xp,
      'badge': widget.badge,
    }, SetOptions(merge: true));

    _xpAnimController.forward();
    setState(() => _completed = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text(
          '+${widget.xp} XP • Badge "${widget.badge}" didapat!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          /// ================= VIDEO =================
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                if (!_showPlayer)
                  GestureDetector(
                    onTap: () => setState(() => _showPlayer = true),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(thumbnailUrl, fit: BoxFit.cover),
                        Container(color: Colors.black.withOpacity(0.35)),
                        const Center(
                          child: Icon(Icons.play_circle_fill,
                              size: 76, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                if (_showPlayer)
                  InAppWebView(
                    initialUrlRequest:
                    URLRequest(url: WebUri(widget.contentUrl)),
                    initialSettings: InAppWebViewSettings(
                      javaScriptEnabled: true,
                      mediaPlaybackRequiresUserGesture: false,
                    ),
                    onProgressChanged: (_, progress) {
                      setState(() => _progress = progress / 100);
                    },
                  ),
                if (_showPlayer && _progress < 1)
                  LinearProgressIndicator(value: _progress),
              ],
            ),
          ),

          /// ================= CONTENT =================
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 12,
                          color: Colors.black.withOpacity(0.06),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _rewardChip(
                            Icons.flash_on, '+${widget.xp} XP', Colors.orange),
                        const SizedBox(width: 10),
                        _rewardChip(
                            Icons.emoji_events, widget.badge, Colors.purple),
                        const Spacer(),
                        if (_completed)
                          const Icon(Icons.check_circle, color: Colors.green),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(widget.title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(widget.description,
                      style: const TextStyle(fontSize: 15, height: 1.6)),
                ],
              ),
            ),
          ),

          /// ================= ACTION BUTTONS =================
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_completed)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.emoji_events, color: Colors.white),
                        label: Text(
                          'Selesaikan & Dapatkan ${widget.xp} XP',
                          style: const TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _completeMaterial,
                      ),
                    ),

                  if (!_completed) const SizedBox(height: 12),

                  /// ================= BUTTON FLASHCARD =================
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.style, color: Colors.white),
                      label: const Text('Lihat Flashcard',
                          style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        // Ambil flashcard dari Firestore
                        final snapshot = await FirebaseFirestore.instance
                            .collection('flashcards')
                            .where('subject_id', isEqualTo: widget.subjectId)
                            .where('material_id', isEqualTo: widget.materialId)
                            .get();

                        final flashcards = snapshot.docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return Flashcard(
                            question: data['question'] ?? '',
                            answer: data['answer'] ?? '',
                          );
                        }).toList();

                        if (flashcards.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                              Text('Belum ada flashcard untuk materi ini.'),
                            ),
                          );
                          return;
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FlashcardPage(
                              flashcards: flashcards,
                              subjectName: widget.title,
                              materialTitle: widget.title,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  /// ================= QUIZ =================
                  if (widget.hasQuiz)
                    FutureBuilder<QuerySnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('quizzes')
                          .where('subject_id', isEqualTo: widget.subjectId)
                          .where('material_id', isEqualTo: widget.materialId)
                          .limit(1)
                          .get(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const SizedBox();
                        }

                        final quizId = snapshot.data!.docs.first.id;

                        return SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.quiz, color: Colors.white),
                            label: const Text('Mulai Quiz',
                                style: TextStyle(color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => QuizQuestionPage(
                                    subjectId: widget.subjectId,
                                    materialId: widget.materialId,
                                    quizId: quizId,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(text,
              style: TextStyle(fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
