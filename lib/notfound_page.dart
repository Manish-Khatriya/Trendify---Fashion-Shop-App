//Updated code.
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotFoundPage extends StatefulWidget {
  final String searchedText;

  const NotFoundPage({super.key, required this.searchedText});

  @override
  State<NotFoundPage> createState() => _NotFoundPageState();
}

class _NotFoundPageState extends State<NotFoundPage> {
  final TextEditingController _controller = TextEditingController();

  // 🟢 FIX #1 → Always fetch the document which has a NON-EMPTY image field
  Future<Map<String, dynamic>?> _fetchNotFoundData() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('notFoundScreen')
        .where('image', isGreaterThan: "")   // 👈 only fetch docs with image
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs.first.data();
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _controller.text = widget.searchedText;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          padding: const EdgeInsets.only(top: 45, left: 10, right: 10, bottom: 10),
          color: Colors.white,
          child: FutureBuilder<Map<String, dynamic>?>(
            future: _fetchNotFoundData(),
            builder: (context, snapshot) {
              final data = snapshot.data ?? {};

              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),

                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[200],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 10),
                          const Icon(Icons.search, color: Colors.grey, size: 22),
                          const SizedBox(width: 8),

                          Expanded(
                            child: TextField(
                              controller: _controller,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Search products...',
                                hintStyle: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),

                          // Camera icon
                          if (data['searchBarImage'] != null &&
                              data['searchBarImage'].toString().isNotEmpty)
                            Image.network(
                              data['searchBarImage'],
                              height: 22,
                              width: 22,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.camera_alt_outlined,
                                      color: Colors.grey, size: 22),
                            )
                          else
                            const Icon(Icons.camera_alt_outlined,
                                color: Colors.grey, size: 22),

                          const SizedBox(width: 10),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),

      body: FutureBuilder<Map<String, dynamic>?>(
        future: _fetchNotFoundData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: Text("No data found"));
          }

          final data = snapshot.data!;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  
                  // 🟢 FIX #2 → This image will ALWAYS load now
                  Image.network(
                    data['image'] ?? '',
                    height: 200,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image, size: 80),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    data['title'] ?? '',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    data['subtitle'] ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
