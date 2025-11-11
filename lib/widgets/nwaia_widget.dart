import 'package:daleel_elmouslim/models/nwaia_model.dart';
import 'package:daleel_elmouslim/pages/nwaia_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

class NawaiaWidget extends StatefulWidget {
  const NawaiaWidget({super.key});

  @override
  State<NawaiaWidget> createState() => _NawaiaWidgetState();
}

class _NawaiaWidgetState extends State<NawaiaWidget> {
  final TextEditingController _searchController = TextEditingController();
  List<nwaiaCategory> _filteredCategories = [];

  @override
  void initState() {
    super.initState();
    _filteredCategories = nwaiaCategories;
    _searchController.addListener(_filterCategories);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCategories() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredCategories = nwaiaCategories;
      } else {
        _filteredCategories = nwaiaCategories
            .where((category) =>
                category.name.toLowerCase().contains(query) ||
                category.description.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth > 600;
    final isLargeTablet = screenWidth > 900;

    // Responsive padding
    final EdgeInsets padding = EdgeInsets.all(
      isLargeTablet ? 24 : isTablet ? 20 : 16,
    );

    // Title font size
    final double titleFontSize = isLargeTablet ? 22 : isTablet ? 20 : 18;
    final double titleIconSize = isLargeTablet ? 26 : isTablet ? 24 : 22;

    return Container(
      padding: padding,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عنوان "كل النوايا"
            Row(
              children: [
                Icon(
                  FlutterIslamicIcons.solidTasbihHand,
                  color: Colors.white70,
                  size: titleIconSize,
                ),
                SizedBox(width: isTablet ? 12 : 8),
                Text(
                  'كل النوايا',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: isTablet ? 20 : 15),

            // شريط البحث
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
                border: Border.all(
                  color: const Color(0xFF00C853).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _searchController,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 16 : 14,
                ),
                decoration: InputDecoration(
                  hintText: 'ابحث في النوايا...',
                  hintStyle: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: isTablet ? 16 : 14,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.white.withOpacity(0.7),
                    size: isTablet ? 26 : 22,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: Colors.white.withOpacity(0.7),
                            size: isTablet ? 24 : 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 20 : 16,
                    vertical: isTablet ? 16 : 12,
                  ),
                ),
              ),
            ),
            SizedBox(height: isTablet ? 25 : 20),

            // عدد النتائج
            if (_searchController.text.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: isTablet ? 20 : 15),
                child: Text(
                  'النتائج: ${_filteredCategories.length}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: isTablet ? 16 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

            // شبكة النوايا - Fixed to 3 columns
            _buildThreeColumnGrid(context, screenWidth),
          ],
        ),
      ),
    );
  }

  Widget _buildThreeColumnGrid(BuildContext context, double screenWidth) {
    // Always use 3 columns
    const int crossAxisCount = 3;
    
    // Responsive spacing and sizing
    double mainAxisSpacing;
    double crossAxisSpacing;
    double childAspectRatio;

    if (screenWidth > 900) {
      // Large tablets and desktops
      mainAxisSpacing = 16;
      crossAxisSpacing = 12;
      childAspectRatio = 0.95; // Better proportion for larger screens
    } else if (screenWidth > 600) {
      // Regular tablets
      mainAxisSpacing = 14;
      crossAxisSpacing = 10;
      childAspectRatio = 0.90;
    } else if (screenWidth > 400) {
      // Large phones
      mainAxisSpacing = 12;
      crossAxisSpacing = 8;
      childAspectRatio = 0.85;
    } else {
      // Small phones
      mainAxisSpacing = 10;
      crossAxisSpacing = 6;
      childAspectRatio = 0.80;
    }

    return _filteredCategories.isEmpty
        ? _buildNoResultsWidget(context)
        : GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: mainAxisSpacing,
              crossAxisSpacing: crossAxisSpacing,
              childAspectRatio: childAspectRatio,
            ),
            itemCount: _filteredCategories.length,
            itemBuilder: (context, index) {
              final category = _filteredCategories[index];
              return _buildCategoryCard(context, category);
            },
          );
  }

  Widget _buildNoResultsWidget(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isTablet = mediaQuery.size.width > 600;

    return Container(
      padding: EdgeInsets.all(isTablet ? 60 : 40),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            color: Colors.white.withOpacity(0.5),
            size: isTablet ? 80 : 60,
          ),
          SizedBox(height: isTablet ? 24 : 16),
          Text(
            'لا توجد نتائج',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: isTablet ? 20 : 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: isTablet ? 12 : 8),
          Text(
            'جرب كلمات بحث أخرى',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: isTablet ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, nwaiaCategory category) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth > 600;
    final isLargeTablet = screenWidth > 900;

    // Optimized sizing for better icon and text visibility
    double iconSize;
    double fontSize;
    double cardPadding;
    double iconContainerSize;
    double borderRadius;
    double textSpacing;

    if (isLargeTablet) {
      iconSize = 60; // Increased significantly for better fill
      fontSize = 16;
      cardPadding = 12;
      iconContainerSize = 75;
      borderRadius = 16;
      textSpacing = 12;
    } else if (isTablet) {
      iconSize = 55; // Increased significantly for better fill
      fontSize = 15;
      cardPadding = 10;
      iconContainerSize = 70;
      borderRadius = 14;
      textSpacing = 10;
    } else if (screenWidth > 400) {
      iconSize = 50; // Increased significantly for better fill
      fontSize = 14;
      cardPadding = 8;
      iconContainerSize = 67;
      borderRadius = 12;
      textSpacing = 8;
    } else {
      iconSize = 45; // Increased significantly for better fill
      fontSize = 13;
      cardPadding = 9;
      iconContainerSize = 62;
      borderRadius = 10;
      textSpacing = 6;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00C853).withOpacity(0.15),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: const Color(0xFF00C853).withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NwaiaDetailsPage(category: category),
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // أيقونة الفئة - Enhanced to better fill the container
                Container(
                  width: iconContainerSize,
                  height: iconContainerSize,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00C853),
                        Color(0xFF4CAF50),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C853).withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _buildCategoryIcon(category.icon, iconSize),
                  ),
                ),
                SizedBox(height: textSpacing),

                // اسم الفئة - Better text handling
                Expanded(
                  child: Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: Text(
                      category.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        letterSpacing: 0.2,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.5),
                            offset: const Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(dynamic icon, double size) {
    Widget iconWidget;
    
    if (icon is IconData) {
      iconWidget = Icon(
        icon,
        color: Colors.white,
        size: size,
        // Add fill property for better icon rendering
        fill: 1.0,
      );
    } else if (icon is ImageIcon) {
      iconWidget = ImageIcon(
        icon.image,
        color: Colors.white,
        size: size,
      );
    } else if (icon is String) {
      iconWidget = Icon(
        FlutterIslamicIcons.solidTasbihHand,
        color: Colors.white,
        size: size,
        fill: 1.0,
      );
    } else {
      iconWidget = Icon(
        FlutterIslamicIcons.solidTasbihHand,
        color: Colors.white,
        size: size,
        fill: 1.0,
      );
    }

    return iconWidget;
  }
}