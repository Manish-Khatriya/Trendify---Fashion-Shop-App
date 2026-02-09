//Fully modified code.
// Updated: fuzzy search using Levenshtein-based similarity (token-aware)
// Only search/filter logic changed — UI kept intact.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SearchResultsPage extends StatefulWidget {
  final String searchQuery;
  const SearchResultsPage({Key? key, required this.searchQuery}) : super(key: key);

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Levenshtein distance
  int _levenshtein(String s, String t) {
    final a = s.split('');
    final b = t.split('');
    final n = a.length;
    final m = b.length;

    if (n == 0) return m;
    if (m == 0) return n;

    // build matrix
    List<List<int>> d = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
    for (int i = 0; i <= n; i++) d[i][0] = i;
    for (int j = 0; j <= m; j++) d[0][j] = j;

    for (int i = 1; i <= n; i++) {
      for (int j = 1; j <= m; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        d[i][j] = [
          d[i - 1][j] + 1, // deletion
          d[i][j - 1] + 1, // insertion
          d[i - 1][j - 1] + cost // substitution
        ].reduce((v, e) => v < e ? v : e);
      }
    }
    return d[n][m];
  }

  // Normalized similarity between two words (0..1)
  double _normalizedSimilarity(String a, String b) {
    a = a.toLowerCase();
    b = b.toLowerCase();

    if (a.isEmpty && b.isEmpty) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;

    final dist = _levenshtein(a, b);
    final maxLen = a.length > b.length ? a.length : b.length;
    final sim = 1.0 - (dist / maxLen);
    return sim.clamp(0.0, 1.0);
  }

  // Stream
  Stream<QuerySnapshot> _getAllProducts() {
    return FirebaseFirestore.instance.collection('products').snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),

        // Search bar
        title: Container(
          height: 45,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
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
                  decoration: const InputDecoration(border: InputBorder.none),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
              ),

              const SizedBox(width: 5),

              FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('notFoundScreen')
                    .limit(1)
                    .get()
                    .then((s) => s.docs.first),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Icon(Icons.camera_alt_outlined,
                        color: Colors.grey, size: 22);
                  }

                  final url = snapshot.data!.get('searchBarImage');

                  return Image.network(
                    url,
                    height: 22,
                    width: 22,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.camera_alt_outlined,
                            color: Colors.grey, size: 22),
                  );
                },
              ),

              const SizedBox(width: 10),
            ],
          ),
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),
          const _CategoryTabs(),
          const SizedBox(height: 10),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getAllProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final searchText = _controller.text.toLowerCase().trim();
                final allProducts = snapshot.data!.docs;

                // If search text empty -> show all
                if (searchText.isEmpty) {
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: allProducts.length,
                    itemBuilder: (context, index) {
                      final product = allProducts[index].data() as Map<String, dynamic>;
                      return _buildProductCard(product);
                    },
                  );
                }

                // token-aware fuzzy matching using normalized Levenshtein similarity
                const double threshold = 0.60; // adjust if you want stricter/looser matching
                final searchTokens = searchText.split(' ').where((t) => t.isNotEmpty).toList();

                final filteredProducts = allProducts.where((doc) {
                  final rawName = doc['name'].toString();
                  final name = rawName
                      .toLowerCase()
                      .replaceAll(RegExp(r'\s+'), ' ')
                      .replaceAll('\n', '')
                      .replaceAll('\r', '')
                      .replaceAll('\t', '')
                      .replaceAll('\u200B', '')
                      .trim();

                  final nameTokens = name.split(' ').where((t) => t.isNotEmpty).toList();

                  // For each search token, pick the best similarity against any name token
                  List<double> bestScores = [];
                  for (final sToken in searchTokens) {
                    double best = 0.0;
                    for (final nToken in nameTokens) {
                      final sim = _normalizedSimilarity(nToken, sToken);
                      if (sim > best) best = sim;
                    }
                    bestScores.add(best);
                  }

                  // Compute average best score across search tokens
                  final avgScore = bestScores.reduce((a, b) => a + b) / bestScores.length;

                  // Include product only if average >= threshold
                  return avgScore >= threshold;
                }).toList();

                if (filteredProducts.isEmpty) {
                  return const Center(
                    child: Text(
                      "Trends Not Found\nDid you accidentally type something wrong?",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.65,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index].data() as Map<String, dynamic>;
                    return _buildProductCard(product);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Helper to keep UI code single place
  Widget _buildProductCard(Map<String, dynamic> product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                    child: Image.network(
                      product['imageUrl'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.broken_image, size: 40);
                      },
                    ),
                  ),
                ),

                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      children: [
                        if (product['ratingIconUrl'] != null)
                          Image.network(
                            product['ratingIconUrl'],
                            height: 12,
                            width: 12,
                            errorBuilder: (c, e, s) => const Icon(Icons.star, size: 12),
                          ),
                        const SizedBox(width: 3),
                        Text(
                          product['rating'].toString(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Positioned(
                  top: 6,
                  right: 6,
                  child: Image.network(
                    product['wishlistIconUrl'],
                    height: 25,
                    width: 25,
                    errorBuilder: (_, __, ___) => const Icon(Icons.favorite_border),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  product['price'],
                  style: const TextStyle(
                    color: Color(0xFF7EA08B),
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Category Tabs
class _CategoryTabs extends StatefulWidget {
  //const _CategoryTabs({super.key});
  const _CategoryTabs({Key? key}) : super(key: key);


  @override
  State<_CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends State<_CategoryTabs> {
  int selectedIndex = 0;
  final List<String> tabs = ["Discover", "Women", "Men", "Shoe"];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(tabs.length, (index) {
        bool isSelected = selectedIndex == index;

        return GestureDetector(
          onTap: () => setState(() => selectedIndex = index),
          child: Container(
            width: 75,
            height: 35,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF7EA08B) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isSelected ? const Color(0xFF7EA08B) : Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}


