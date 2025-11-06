//Best code.
/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<Map<String, dynamic>?> getBannerData() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection('banners').limit(1).get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data() as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error fetching banner: $e');
    }
    return null;
  }

  Stream<QuerySnapshot> getProductsStream() {
    return FirebaseFirestore.instance
        .collection('products')
        .orderBy('order')
        .snapshots();
  }

  Stream<QuerySnapshot> getCategoriesStream() {
    return FirebaseFirestore.instance
        .collection('categories')
        .orderBy('order')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Trendify',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Image.asset('assets/image.png'),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: Image.asset('assets/notification.png'),
            onPressed: () {},
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔍 Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[200],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey, size: 20),
                    SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Search Trends',
                          hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 🖼️ Banner
              FutureBuilder<Map<String, dynamic>?>(
                future: getBannerData(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text('Error loading banner');
                  } else if (!snapshot.hasData || snapshot.data == null) {
                    return const Text('No banner available');
                  } else {
                    final banner = snapshot.data!;
                    return Container(
                      height: 165,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Image.network(
                            banner['imageUrl'],
                            height: 165,
                            width: double.infinity,
                            fit: BoxFit.fill,
                          ),
                          Container(
                            height: 165,
                            width: double.infinity,
                            color: Colors.black.withOpacity(0.35),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  banner['title'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "Today's Special!",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "Get discount for every\norder, only valid for today.",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),

              const _CategoryTabs(),
              const SizedBox(height: 16),

              // 🛍️ Product Section (1st)
              StreamBuilder<QuerySnapshot>(
                stream: getProductsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text('Error loading products');
                  } else if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Text('No products found');
                  }

                  final products = snapshot.data!.docs;

                  return SizedBox(
                    height: 320,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product =
                            products[index].data() as Map<String, dynamic>;
                        final double itemWidth = 190;
                        final double imageHeight = 220;

                        return Container(
                          width: itemWidth,
                          margin: const EdgeInsets.only(right: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: itemWidth,
                                height: imageHeight,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Image.network(
                                        product['imageUrl'],
                                        fit: BoxFit.fill,
                                        errorBuilder: (c, e, s) => Container(
                                          color: Colors.grey[200],
                                          child: const Center(
                                            child: Icon(Icons.broken_image),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Row(
                                          children: [
                                            if (product['ratingIconUrl'] !=
                                                null)
                                              Image.network(
                                                product['ratingIconUrl'],
                                                height: 12,
                                                width: 12,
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
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: product['wishlistIconUrl'] != null
                                            ? Image.network(
                                                product['wishlistIconUrl'],
                                                height: 16,
                                                width: 16,
                                              )
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['name'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['price'] ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF7EA08B),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 4),

              // 🔸 Categories Section
              StreamBuilder<QuerySnapshot>(
                stream: getCategoriesStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text('Error loading categories');
                  } else if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Text('No categories found');
                  }

                  final categories = snapshot.data!.docs;

                  return Column(
                    children: List.generate((categories.length / 2).ceil(), (i) {
                      final leftIndex = i * 2;
                      final rightIndex = leftIndex + 1;
                      final left =
                          categories[leftIndex].data() as Map<String, dynamic>;
                      final right = rightIndex < categories.length
                          ? categories[rightIndex].data() as Map<String, dynamic>
                          : null;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _CategoryBox(category: left),
                            if (right != null) _CategoryBox(category: right),
                          ],
                        ),
                      );
                    }),
                  );
                },
              ),

              const SizedBox(height: 18),

              // 🆕 New Arrival Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    "New Arrival",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    "View All",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 🛍️ Product Section (2nd - Duplicate)
              StreamBuilder<QuerySnapshot>(
                stream: getProductsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text('Error loading products');
                  } else if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Text('No products found');
                  }

                  final products = snapshot.data!.docs;

                  return SizedBox(
                    height: 320,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product =
                            products[index].data() as Map<String, dynamic>;
                        final double itemWidth = 190;
                        final double imageHeight = 220;

                        return Container(
                          width: itemWidth,
                          margin: const EdgeInsets.only(right: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: itemWidth,
                                height: imageHeight,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Image.network(
                                        product['imageUrl'],
                                        fit: BoxFit.fill,
                                        errorBuilder: (c, e, s) => Container(
                                          color: Colors.grey[200],
                                          child: const Center(
                                            child: Icon(Icons.broken_image),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Row(
                                          children: [
                                            if (product['ratingIconUrl'] !=
                                                null)
                                              Image.network(
                                                product['ratingIconUrl'],
                                                height: 12,
                                                width: 12,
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
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: product['wishlistIconUrl'] != null
                                            ? Image.network(
                                                product['wishlistIconUrl'],
                                                height: 16,
                                                width: 16,
                                              )
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['name'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['price'] ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF7EA08B),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

// 🔹 Category Box Widget
class _CategoryBox extends StatelessWidget {
  final Map<String, dynamic> category;
  const _CategoryBox({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      height: 85,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F5),
        image: category['backgroundUrl'] != null
            ? DecorationImage(
                image: NetworkImage(category['backgroundUrl']),
                fit: BoxFit.fill,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                category['title'] ?? '',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (category['imageUrl'] != null)
              Image.network(
                category['imageUrl'],
                width: 50,
                height: 50,
                fit: BoxFit.contain,
              ),
          ],
        ),
      ),
    );
  }
}

// 🟢 Category Tabs
class _CategoryTabs extends StatefulWidget {
  const _CategoryTabs({super.key});

  @override
  State<_CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends State<_CategoryTabs> {
  int selectedIndex = 0;
  final List<String> tabs = ["Discover", "Women", "Men", "Shoe"];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(tabs.length, (index) {
        bool isSelected = selectedIndex == index;
        return GestureDetector(
          onTap: () => setState(() => selectedIndex = index),
          child: Container(
            width: 75,
            height: 35,
            decoration: BoxDecoration(
              color: isSelected ? Colors.green : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? Colors.green : Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}*/

//2nd option.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<Map<String, dynamic>?> getBannerData() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection('banners').limit(1).get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data() as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error fetching banner: $e');
    }
    return null;
  }

  Stream<QuerySnapshot> getProductsStream() {
    return FirebaseFirestore.instance
        .collection('products')
        .orderBy('order')
        .snapshots();
  }

  Stream<QuerySnapshot> getCategoriesStream() {
    return FirebaseFirestore.instance
        .collection('categories')
        .orderBy('order')
        .snapshots();
  }
  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: const Text(
        'Trendify',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,

      // 👇 LEFT ICON (modified)
      leading: Padding(
        padding: const EdgeInsets.only(left: 8), // shifts icon slightly right
        child: IconButton(
          //padding: EdgeInsets.zero, // removes default padding
          icon: SizedBox(
            width: 22, // control size (try 20–24 if needed)
            height: 22,
            child: Image.asset('assets/image.png'),
          ),
          onPressed: () {},
        ),
      ),

   
      // 👇 RIGHT ICON (notification, unchanged)
      /*actions: [
        IconButton(
          padding: const EdgeInsets.only(right: 8), // keeps symmetry
          icon: Image.asset(
            'assets/notification.png',
            width: 34,
            height: 25,
          ),
          onPressed: () {},
        ),
      ],
    ),*/

    actions: [
  Padding(
    padding: const EdgeInsets.only(right: 8),
    child: GestureDetector(
      onTap: () {},
      child: Image.asset(
        'assets/notification.png',
        width: 34, // 👈 change size here
        height: 40,
      ),
    ),
  ),
],
    ),
  

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔍 Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[200],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey, size: 22),
                    SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Search Trends..',
                          hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 🖼️ Banner
              FutureBuilder<Map<String, dynamic>?>(
                future: getBannerData(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text('Error loading banner');
                  } else if (!snapshot.hasData || snapshot.data == null) {
                    return const Text('No banner available');
                  } else {
                    final banner = snapshot.data!;
                    return Container(
                      height: 165,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Image.network(
                            banner['imageUrl'],
                            height: 165,
                            width: double.infinity,
                            fit: BoxFit.fill,
                          ),
                          Container(
                            height: 165,
                            width: double.infinity,
                            color: Colors.black.withOpacity(0.35),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  banner['title'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "Today's Special!",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "Get discount for every\norder, only valid for today.",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),

              const _CategoryTabs(),
              const SizedBox(height: 16),

              // 🛍️ Product Section (1st)
              StreamBuilder<QuerySnapshot>(
                stream: getProductsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text('Error loading products');
                  } else if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Text('No products found');
                  }

                  final products = snapshot.data!.docs;

                  return SizedBox(
                    height: 320,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product =
                            products[index].data() as Map<String, dynamic>;
                        final double itemWidth = 190;
                        final double imageHeight = 220;

                        return Container(
                          width: itemWidth,
                          margin: const EdgeInsets.only(right: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: itemWidth,
                                height: imageHeight,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Image.network(
                                        product['imageUrl'],
                                        fit: BoxFit.fill,
                                        errorBuilder: (c, e, s) => Container(
                                          color: Colors.white,
                                          child: const Center(
                                            child: Icon(Icons.broken_image),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Row(
                                          children: [
                                            if (product['ratingIconUrl'] !=
                                                null)
                                              Image.network(
                                                product['ratingIconUrl'],
                                                height: 12,
                                                width: 12,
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
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: product['wishlistIconUrl'] != null
                                            ? Image.network(
                                                product['wishlistIconUrl'],
                                                height: 25,
                                                width: 25,
                                              )
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['name'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['price'] ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF7EA08B),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 4),

              // 🔸 Categories Section
              StreamBuilder<QuerySnapshot>(
                stream: getCategoriesStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text('Error loading categories');
                  } else if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Text('No categories found');
                  }

                  final categories = snapshot.data!.docs;

                  return Column(
                    children: List.generate((categories.length / 2).ceil(), (i) {
                      final leftIndex = i * 2;
                      final rightIndex = leftIndex + 1;
                      final left =
                          categories[leftIndex].data() as Map<String, dynamic>;
                      final right = rightIndex < categories.length
                          ? categories[rightIndex].data() as Map<String, dynamic>
                          : null;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _CategoryBox(category: left),
                            if (right != null) _CategoryBox(category: right),
                          ],
                        ),
                      );
                    }),
                  );
                },
              ),

              const SizedBox(height: 18),

              // 🆕 New Arrival Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    "New Arrival",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    "View All",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 🛍️ Product Section (2nd - Duplicate)
              StreamBuilder<QuerySnapshot>(
                stream: getProductsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text('Error loading products');
                  } else if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Text('No products found');
                  }

                  final products = snapshot.data!.docs;

                  return SizedBox(
                    height: 320,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product =
                            products[index].data() as Map<String, dynamic>;
                        final double itemWidth = 190;
                        final double imageHeight = 220;

                        return Container(
                          width: itemWidth,
                          margin: const EdgeInsets.only(right: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: itemWidth,
                                height: imageHeight,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Image.network(
                                        product['imageUrl'],
                                        fit: BoxFit.fill,
                                        errorBuilder: (c, e, s) => Container(
                                          color: Colors.white,
                                          child: const Center(
                                            child: Icon(Icons.broken_image),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Row(
                                          children: [
                                            if (product['ratingIconUrl'] !=
                                                null)
                                              Image.network(
                                                product['ratingIconUrl'],
                                                height: 12,
                                                width: 12,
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
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: product['wishlistIconUrl'] != null
                                            ? Image.network(
                                                product['wishlistIconUrl'],
                                                height: 25,
                                                width: 25,
                                              )
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['name'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['price'] ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF7EA08B),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),

      // ✅ Firebase Bottom Navigation Bar Added Here
      bottomNavigationBar: const BottomNavBarFromFirebase(),
    );
  }
}

// 🔹 Category Box Widget
class _CategoryBox extends StatelessWidget {
  final Map<String, dynamic> category;
  const _CategoryBox({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      height: 85,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F5),
        image: category['backgroundUrl'] != null
            ? DecorationImage(
                image: NetworkImage(category['backgroundUrl']),
                fit: BoxFit.fill,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                category['title'] ?? '',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (category['imageUrl'] != null)
              Image.network(
                category['imageUrl'],
                width: 50,
                height: 50,
                fit: BoxFit.contain,
              ),
          ],
        ),
      ),
    );
  }
}

// 🟢 Category Tabs
class _CategoryTabs extends StatefulWidget {
  const _CategoryTabs({super.key});

  @override
  State<_CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends State<_CategoryTabs> {
  int selectedIndex = 0;
  final List<String> tabs = ["Discover", "Women", "Men", "Shoe"];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(tabs.length, (index) {
        bool isSelected = selectedIndex == index;
        return GestureDetector(
          onTap: () => setState(() => selectedIndex = index),
          child: Container(
            width: 75,
            height: 35,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF7EA08B) : Colors.white,
              //color: isSelected ? const Color.fromARGB(255, 42, 129, 73) : Colors.white, // 👈 yaha change
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isSelected ? const Color(0xFF7EA08B) : Colors.white,
                //color: isSelected ? const Color(0xFF5FA277) : Colors.grey.shade300, // 👈 yaha change
                //color: isSelected ? const Color.fromARGB(255, 42, 129, 73) : Colors.grey.shade300, // 👈 yaha change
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
// =======================
// Bottom Navigation Widget
// =======================
class BottomNavBarFromFirebase extends StatefulWidget {
  const BottomNavBarFromFirebase({Key? key}) : super(key: key);

  @override
  State<BottomNavBarFromFirebase> createState() =>
      _BottomNavBarFromFirebaseState();
}

 class _BottomNavBarFromFirebaseState extends State<BottomNavBarFromFirebase> {
  int _selectedIndex = 0;
  String? backgroundUrl;
  bool navVisible = true;

  @override
  void initState() {
    super.initState();
    _loadNavDesign();
  }

  Future<void> _loadNavDesign() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('bottom_navigation')
          .doc('navBarDesign')
          .get();
      if (doc.exists) {
        setState(() {
          backgroundUrl = doc.data()?['backgroundUrl'] as String?;
          navVisible = doc.data()?['isVisible'] ?? true;
        });
      }
    } catch (e) {
      debugPrint('Error loading navBarDesign: $e');
    }
  }

  Stream<QuerySnapshot> _navItemsStream() {
    return FirebaseFirestore.instance.collection('bottom_navigation').snapshots();
  }

  @override
  Widget build(BuildContext context) {
    if (!navVisible) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: _navItemsStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container(
            height: 64,
            color: Colors.white,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final docs = snapshot.data!.docs;
        final items = <Map<String, dynamic>>[];
        for (var d in docs) {
          if (d.id == 'navBarDesign') continue;
          final data = d.data() as Map<String, dynamic>;
          items.add({
            'id': d.id,
            'title': data['title'] ?? '',
            'iconUrl': data['iconUrl'] ?? '',
            'order': data['order'] ?? 999,
            'isActive': data['isActive'] ?? false,
            'backgroundUrl': data['backgroundUrl'] ?? null,
          });
        }

        items.sort((a, b) {
          final ao = a['order'] as num;
          final bo = b['order'] as num;
          return ao.compareTo(bo);
        });

        if (items.isEmpty) {
          return Container(
            height: 64,
            color: Colors.white,
            child: const Center(child: Text('No navigation items found')),
          );
        }

        return Container(
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            image: backgroundUrl != null && backgroundUrl!.isNotEmpty
                ? DecorationImage(
                    image: NetworkImage(backgroundUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly, // ✅ spacing fixed
              children: List.generate(items.length, (index) {
                final item = items[index];
                final bool isSelected = index == _selectedIndex;

                // ✅ Added small horizontal padding
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                    child: SizedBox(
                      height: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if ((item['iconUrl'] as String).isNotEmpty)
                            Image.network(
                              item['iconUrl'] as String,
                              height: 22,
                              width: 22,
                              errorBuilder: (c, e, s) => const Icon(
                                Icons.help_outline,
                                size: 22,
                              ),
                            )
                          else
                            const SizedBox(height: 22, width: 22),

                          const SizedBox(height: 4),
                          Text(
                            item['title'] ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.green : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

