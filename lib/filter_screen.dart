import 'dart:ui';
import 'package:flutter/material.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  // Selected states
  int selectedCategory = 1; // Men selected from screenshot
  int selectedRating = 0;
  int selectedSize = 3; // L selected
  int selectedColor = 0;

  RangeValues priceRange = const RangeValues(20, 80);

  final List<String> categories = [
    "Women",
    "Men",
    "Shoe",
    "Bag",
    "Luxury",
    "Kids",
    "Sports",
    "Beauty",
    "Lifestyle",
    "Other",
  ];

  final List<String> priceLabels = [
    "\$1 - \$50",
    "\$51 - \$100",
    "\$101 - \$150",
    "\$151 - \$200",
    "\$201 - \$250",
    "\$251 - \$300",
    "\$300 & up",
  ];

  final List<String> ratings = ["3★ & up", "4★ & up", "5★"];

  final List<String> sizes = [
    "XXS",
    "XS",
    "S",
    "M",
    "L",
    "XL",
    "XXL",
    "35",
    "36",
    "37",
    "38",
    "39",
    "40",
    "41",
    "42",
    "43",
    "44",
    "45",
  ];

  final List<Color> colorChoices = [
    Colors.indigo,
    Colors.red,
    Colors.purple,
    Colors.deepPurple,
    Colors.blue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.yellow,
    Colors.orange,
    Colors.deepOrange,
    Colors.pink,
    Colors.lime,
    Colors.blueGrey,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Stack(
          children: [
            // ======================== BLUR BACKGROUND ========================
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),

            // ============================== CONTENT ==============================
            Column(
              children: [
                // ----------------------- HEADER -----------------------
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Icon(Icons.close, size: 26),
                      Text(
                        "Filter",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 26), // just to balance the layout
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ----------------------- CATEGORY -----------------------
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text("Categories",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700)),
                            Text("See All →",
                                style: TextStyle(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 14),

                        Wrap(
                          spacing: 10,
                          runSpacing: 12,
                          children: List.generate(categories.length, (i) {
                            bool selected = selectedCategory == i;
                            return GestureDetector(
                              onTap: () => setState(() => selectedCategory = i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: selected ? Colors.black : Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                      color: Colors.grey.shade300, width: 1),
                                ),
                                child: Text(
                                  categories[i],
                                  style: TextStyle(
                                    color:
                                        selected ? Colors.white : Colors.black,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 26),

                        // ----------------------- PRICE -----------------------
                        const Text("Price",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),

                        RangeSlider(
                          values: priceRange,
                          min: 0,
                          max: 100,
                          divisions: 100,
                          activeColor: const Color(0xFF7EA08B),
                          onChanged: (v) => setState(() => priceRange = v),
                        ),

                        Wrap(
                          spacing: 10,
                          runSpacing: 12,
                          children: priceLabels.map((label) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                    color: Colors.grey.shade300, width: 1),
                              ),
                              child: Text(
                                label,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 26),

                        // ----------------------- RATING -----------------------
                        const Text("Rating",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),

                        Row(
                          children: List.generate(ratings.length, (i) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 22),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => selectedRating = i),
                                child: Row(
                                  children: [
                                    Icon(Icons.star,
                                        color: selectedRating == i
                                            ? Colors.orange
                                            : Colors.grey,
                                        size: 20),
                                    const SizedBox(width: 6),
                                    Text(
                                      ratings[i],
                                      style: TextStyle(
                                          color: selectedRating == i
                                              ? Colors.black
                                              : Colors.grey.shade700,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 26),

                        // ----------------------- SIZE -----------------------
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text("Size",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700)),
                            Text("See All →",
                                style: TextStyle(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 10,
                          runSpacing: 12,
                          children: List.generate(sizes.length, (i) {
                            bool selected = selectedSize == i;
                            return GestureDetector(
                              onTap: () => setState(() => selectedSize = i),
                              child: Container(
                                width: 55,
                                height: 55,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFF7EA08B)
                                      : Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.grey.shade300, width: 1),
                                ),
                                child: Text(
                                  sizes[i],
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.black87,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 26),

                        // ----------------------- COLOR -----------------------
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text("Color",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700)),
                            Text("See All →",
                                style: TextStyle(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 14),

                        Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: List.generate(colorChoices.length, (i) {
                            bool selected = selectedColor == i;
                            return GestureDetector(
                              onTap: () => setState(() => selectedColor = i),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: colorChoices[i],
                                  shape: BoxShape.circle,
                                ),
                                child: selected
                                    ? const Icon(Icons.check,
                                        color: Colors.white, size: 22)
                                    : null,
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ======================== FOOTER BUTTONS ========================
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: Colors.grey.shade400, width: 1),
                        ),
                        child: const Text(
                          "Reset",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7EA08B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "Apply",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
