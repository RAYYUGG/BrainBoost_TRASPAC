import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class MaterialDetailWebViewPage extends StatefulWidget {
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
  State<MaterialDetailWebViewPage> createState() => _MaterialDetailWebViewPageState();
}

class _MaterialDetailWebViewPageState extends State<MaterialDetailWebViewPage> {
  late InAppWebViewController webViewController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          /// Info Card
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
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
                Text(
                  widget.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.className,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.description.isNotEmpty ? widget.description : 'Tidak ada deskripsi',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.4),
                ),
              ],
            ),
          ),

          /// WebView
          Expanded(
            child: InAppWebView(
              initialUrlRequest: widget.url.isNotEmpty
                  ? URLRequest(url: WebUri(widget.url))
                  : null,
              initialOptions: InAppWebViewGroupOptions(
                crossPlatform: InAppWebViewOptions(
                  javaScriptEnabled: true,
                ),
              ),
              onWebViewCreated: (controller) {
                webViewController = controller;
              },
            ),
          ),
        ],
      ),
    );
  }
}
