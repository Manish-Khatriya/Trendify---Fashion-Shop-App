// lib/sort_screen.dart
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SortScreen extends StatefulWidget {
  const SortScreen({super.key});

  @override
  State<SortScreen> createState() => _SortScreenState();
}

class _SortScreenState extends State<SortScreen> {
  // Firebase stream (keeps as you had)
  Stream<QuerySnapshot> getProductsStream() {
    return FirebaseFirestore.instance
        .collection('products')
        .orderBy('order')
        .snapshots();
  }

  // Selected index for sort (to reflect radio selection)
  int selectedSortIndex = 0;

  final List<String> tabs = ['Discover', 'Women', 'Men', 'Shoe'];
  int selectedTab = 0;

  final List<String> sortOptions = [
    'Most Suitable',
    'Popularity',
    'Top Rated',
    'Price High to Low',
    'Price Low to High',
    'Latest Arrival',
    'Discount',
  ];

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,

      // AppBar with bit more height so the search box sits slightly lower (as requested)
      /*appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: const Padding(
            padding: EdgeInsets.only(top: 12.0, left: 6.0),
            child: Icon(Icons.arrow_back, color: Colors.black),
          ),
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: _buildSearchBox(),
          ),
        ),
      ),*/
      appBar: PreferredSize(
  preferredSize: const Size.fromHeight(68),
  child: ClipRect(
    child: Stack(
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              color: Colors.white.withOpacity(0.15),
            ),
          ),
        ),

        AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const Padding(
            padding: EdgeInsets.only(top: 12.0, left: 6.0),
            child: Icon(Icons.arrow_back, color: Colors.black),
          ),
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: _buildSearchBox(),
          ),
        ),
      ],
    ),
  ),
      ),

      body: Column(
        children: [
          // Tabs row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(tabs.length, (i) {
                final active = selectedTab == i;
                return GestureDetector(
                  onTap: () => setState(() => selectedTab = i),
                  child: Container(
                    width: 80,
                    height: 36,
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF7EA08B) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: active ? const Color(0xFF7EA08B) : Colors.grey.shade200,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        tabs[i],
                        style: TextStyle(
                          color: active ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 6),

          // TOP HALF (products) and BOTTOM HALF (sort) arranged so they touch exactly
          Expanded(
            child: Column(
              children: [
                // TOP: Products area (takes roughly half height)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: StreamBuilder<QuerySnapshot>(
                      stream: getProductsStream(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (!snap.hasData || snap.data!.docs.isEmpty) {
                          return const Center(child: Text('No products found'));
                        }

                        // Take first 2 products (as per your screenshot)
                        final docs = snap.data!.docs.take(2).toList();

                        // Use a Row with fixed widths so the products align nicely
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: docs.map((d) {
                            final Map<String, dynamic> p =
                                d.data() as Map<String, dynamic>;
                            return _productCard(context, p, screenW * 0.44);
                          }).toList(),
                        );
                      },
                    ),
                  ),
                ),

                // BOTTOM: Sort sheet (exactly touches the products)
                // We use a Stack to add a blur/dim behind the white panel while keeping the panel opaque.
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.48, // about half of the screen
                  child: Stack(
                    children: [
                      // Backdrop blur + dim that affects what's behind the sheet (products)
                      Positioned.fill(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                          child: Container(
                            color: Colors.black.withOpacity(0.12),
                          ),
                        ),
                      ),

                      // White sort panel aligned bottom and starting immediately
                      Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: double.infinity,
                          // no top margin so it directly follows the product area
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18.0, vertical: 14.0),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(22.0)),
                            // subtle border to match screenshot feel
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: Offset(0, -2),
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              // small handle
                              Container(
                                height: 6,
                                width: 56,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Title
                              const Text(
                                'Sort',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              const SizedBox(height: 10),
                              const Divider(height: 1),
                              const SizedBox(height: 6),

                              // Options list (radio-style)
                              Expanded(
                                child: ListView.separated(
                                  physics: const BouncingScrollPhysics(),
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 6),
                                  itemCount: sortOptions.length,
                                  itemBuilder: (context, idx) {
                                    final title = sortOptions[idx];
                                    final selected = selectedSortIndex == idx;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() => selectedSortIndex = idx);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 6.0),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            // custom radio circle
                                            Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: selected
                                                      ? const Color(0xFF7EA08B)
                                                      : Colors.grey.shade400,
                                                  width: 2,
                                                ),
                                              ),
                                              child: selected
                                                  ? const Center(
                                                      child: Icon(Icons.check,
                                                          size: 14,
                                                          color:
                                                              Color(0xFF7EA08B)),
                                                    )
                                                  : const SizedBox.shrink(),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Text(
                                                title,
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: selected
                                                      ? FontWeight.w700
                                                      : FontWeight.w600,
                                                  color: selected
                                                      ? Colors.black
                                                      : Colors.grey.shade700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---- Search box widget (centered in app bar)
  Widget _buildSearchBox() {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search Trends..',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.camera_alt, size: 18),
              onPressed: () {},
            ),
          )
        ],
      ),
    );
  }

  // ---- Product card widget (rating left, wishlist right). width param keeps consistent spacing.
  Widget _productCard(BuildContext context, Map<String, dynamic> p, double width) {
    return Container(
      width: width,
      margin: const EdgeInsets.only(bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // image container
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  // fallback safe access
                  (p['imageUrl'] ?? '') as String,
                  height: 190,
                  width: width,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 190,
                    width: width,
                    color: Colors.grey.shade200,
                    child: const Center(child: Icon(Icons.broken_image)),
                  ),
                ),
              ),

              // rating (left)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.94),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      if (p['ratingIconUrl'] != null && (p['ratingIconUrl'] as String).isNotEmpty)
                        Image.network(p['ratingIconUrl'], height: 12, width: 12, errorBuilder: (_, __, ___) => const SizedBox()),
                      if (p['ratingIconUrl'] != null) const SizedBox(width: 6),
                      Text(
                        (p['rating'] ?? '').toString(),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),

              // wishlist (right)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.94),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: p['wishlistIconUrl'] != null && (p['wishlistIconUrl'] as String).isNotEmpty
                      ? Image.network(p['wishlistIconUrl'], height: 20, width: 20, errorBuilder: (_, __, ___) => const Icon(Icons.favorite_border))
                      : const Icon(Icons.favorite_border, size: 20),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            (p['name'] ?? '').toString(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),

          const SizedBox(height: 6),

          Text(
            (p['price'] ?? '').toString(),
            style: const TextStyle(
              color: Color(0xFF7EA08B),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
