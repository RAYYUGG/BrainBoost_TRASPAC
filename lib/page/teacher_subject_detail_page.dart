import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

class TeacherSubjectDetailPage extends StatelessWidget {
  final String subjectId;
  final String subjectName;

  const TeacherSubjectDetailPage({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: Text(subjectName),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('subjects')
            .doc(subjectId)
            .collection('materials')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _emptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final title = data['title'] ?? '-';
              final description = data['description'] ?? '';
              final type = data['type'] ?? 'link';
              final className = data['class_name'] ?? 'Semua Kelas';
              final url = data['content_url'] ?? '';

              return _materialCard(
                context,
                title: title,
                description: description,
                type: type,
                className: className,
                url: url,
              );
            },
          );
        },
      ),
    );
  }

  /// ================= MATERIAL CARD =================
  Widget _materialCard(
      BuildContext context, {
        required String title,
        required String description,
        required String type,
        required String className,
        required String url,
      }) {
    final iconData = _iconByType(type);
    final color = _colorByType(type);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(iconData, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      className,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              _typeBadge(type),
            ],
          ),

          const SizedBox(height: 12),

          /// DESCRIPTION
          Text(
            description.isNotEmpty ? description : 'Tidak ada deskripsi',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 14),

          /// ACTION BUTTON
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                if (url.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('URL materi tidak tersedia')),
                  );
                  return;
                }

                // Handle berdasarkan tipe
                if (type == 'video') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MaterialDetailWebViewPage(
                        title: title,
                        description: description,
                        className: className,
                        url: url,
                      ),
                    ),
                  );
                } else if (type == 'pdf') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfViewerPage(
                        title: title,
                        url: url,
                      ),
                    ),
                  );
                } else {
                  launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.visibility),
              label: const Text('Lihat Materi'),
            ),
          ),
        ],
      ),
    );
  }

  /// ================= TYPE BADGE =================
  Widget _typeBadge(String type) {
    final color = _colorByType(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        type.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text(
            'Belum ada materi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            'Tambahkan materi untuk mulai mengajar 📚',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  /// ================= HELPERS =================
  IconData _iconByType(String type) {
    switch (type) {
      case 'video':
        return Icons.play_circle_fill;
      case 'pdf':
        return Icons.picture_as_pdf;
      default:
        return Icons.link;
    }
  }

  Color _colorByType(String type) {
    switch (type) {
      case 'video':
        return Colors.redAccent;
      case 'pdf':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}

/// ================== WEBVIEW PAGE ==================
class MaterialDetailWebViewPage extends StatelessWidget {
  final String title;
  final String description;
  final String className;
  final String url;

  const MaterialDetailWebViewPage({
    super.key,
    required this.title,
    required this.description,
    required this.className,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.deepPurple),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(className, style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 12),
                Text(description, style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
          ),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(url)),
              initialOptions: InAppWebViewGroupOptions(
                crossPlatform: InAppWebViewOptions(javaScriptEnabled: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ================== PDF VIEWER ==================
class PdfViewerPage extends StatelessWidget {
  final String title;
  final String url;

  const PdfViewerPage({super.key, required this.title, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.deepPurple),
      body: SfPdfViewer.network(url),
    );
  }
}
