import 'package:daleel_elmouslim/services/mushaf_page_services.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran;
import 'package:daleel_elmouslim/pages/surah_detail_page.dart' hide BookmarkService, Bookmark;
import 'package:daleel_elmouslim/models/surah_model.dart';

class QuraanWidget extends StatefulWidget {
  const QuraanWidget({super.key});

  @override
  State<QuraanWidget> createState() => _QuraanWidgetState();
}

class _QuraanWidgetState extends State<QuraanWidget> {
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  List<SurahInfo> _allSurahs = [];
  List<SurahInfo> _filteredSurahs = [];

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  void _loadSurahs() {
    _allSurahs = List.generate(quran.totalSurahCount, (index) {
      final surahNumber = index + 1;
      try {
        return SurahInfo(
          number: surahNumber,
          arabicName: quran.getSurahNameArabic(surahNumber),
          englishName: quran.getSurahNameEnglish(surahNumber),
          verseCount: quran.getVerseCount(surahNumber),
          placeOfRevelation: quran.getPlaceOfRevelation(surahNumber),
          juzNumber: quran.getJuzNumber(surahNumber, 1),
        );
      } catch (e) {
        return SurahInfo(
          number: surahNumber,
          arabicName: 'سورة $surahNumber',
          englishName: 'Surah $surahNumber',
          verseCount: 1,
          placeOfRevelation: 'Makkah',
          juzNumber: 1,
        );
      }
    });
    _filteredSurahs = List.from(_allSurahs);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterSurahs(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        _filteredSurahs = List.from(_allSurahs);
      } else {
        _filteredSurahs = _allSurahs.where((surah) {
          return surah.arabicName.contains(query) ||
              surah.englishName.toLowerCase().contains(query.toLowerCase()) ||
              surah.number.toString().contains(query);
        }).toList();
      }
    });
  }

  void _navigateToSurah(BuildContext context, SurahInfo surah) {
    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SurahDetailPage(
            surahNumber: surah.number,
            surahInfo: surah,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في فتح السورة: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToBookmark(Bookmark bookmark) {
    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SurahDetailPage(
            surahNumber: bookmark.surahNumber,
            startingVerse: bookmark.verseNumber,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في فتح المرجعية: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showQuickAccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0D1B2A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Color(0xFF00C853), width: 2),
        ),
        title: Column(
          children: [
            const Text(
              'الوصول السريع',
              style: TextStyle(color: Color(0xFF00C853), fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            Container(
              height: 2,
              width: 50,
              margin: const EdgeInsets.only(top: 8),
              color: const Color(0xFF00C853),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: Column(
            children: [
              // Last reading position
              _buildLastPositionCard(),
              
              const SizedBox(height: 15),
              
              // Recent bookmarks
              const Text(
                'المرجعيات الحديثة:',
                style: TextStyle(
                  color: Color(0xFF00C853),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              
              const SizedBox(height: 10),
              
              Expanded(
                child: _buildRecentBookmarks(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'إغلاق',
              style: TextStyle(color: Color(0xFF00C853)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastPositionCard() {
    final lastPosition = BookmarkService.getLastPosition();
    
    if (lastPosition == null) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.history,
              color: Colors.grey,
              size: 30,
            ),
            SizedBox(width: 15),
            Expanded(
              child: Text(
                'لا يوجد موضع قراءة محفوظ',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      );
    }

    try {
      final surahName = quran.getSurahNameArabic(lastPosition.surahNumber);
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF00C853).withOpacity(0.2),
              const Color(0xFF4CAF50).withOpacity(0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF00C853).withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.pop(context);
              _navigateToBookmark(lastPosition);
            },
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C853),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.history,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  
                  const SizedBox(width: 15),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'آخر موضع قراءة',
                          style: TextStyle(
                            color: Color(0xFF00C853),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '$surahName - آية ${lastPosition.verseNumber}',
                          style: GoogleFonts.amiriQuran(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (lastPosition.pageNumber != null)
                          Text(
                            'صفحة ${lastPosition.pageNumber} من المصحف',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFF00C853),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.red.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: const Text(
          'خطأ في تحميل آخر موضع قراءة',
          style: TextStyle(
            color: Colors.red,
            fontSize: 14,
          ),
        ),
      );
    }
  }

  Widget _buildRecentBookmarks() {
    final bookmarks = BookmarkService.getBookmarks().take(5).toList();
    
    if (bookmarks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_outline,
              size: 50,
              color: Colors.grey,
            ),
            SizedBox(height: 10),
            Text(
              'لا توجد مرجعيات محفوظة',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: bookmarks.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final bookmark = bookmarks[index];
        
        try {
          final surahName = quran.getSurahNameArabic(bookmark.surahNumber);
          
          return Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF00C853).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  Navigator.pop(context);
                  _navigateToBookmark(bookmark);
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.bookmark,
                        color: Color(0xFF00C853),
                        size: 18,
                      ),
                      
                      const SizedBox(width: 10),
                      
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$surahName - آية ${bookmark.verseNumber}',
                              style: GoogleFonts.amiriQuran(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (bookmark.pageNumber != null)
                              Text(
                                'صفحة ${bookmark.pageNumber}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                      
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: Color(0xFF00C853),
                        size: 12,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        } catch (e) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'خطأ في تحميل المرجعية',
              style: TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0D1B2A),
            const Color(0xFF0D1B2A).withOpacity(0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          // Quick access button only
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: ElevatedButton.icon(
              onPressed: _showQuickAccessDialog,
              icon: const Icon(Icons.speed, size: 18),
              label: const Text(
                'الوصول السريع',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ),

          // Search Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: const Color(0xFF00C853).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSurahs,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'البحث في السور...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 16,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF00C853),
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Colors.white.withOpacity(0.6),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _filterSurahs('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
          ),

          // Surahs List
          Expanded(
            child: _filteredSurahs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 80,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'لا توجد نتائج للبحث',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: _filteredSurahs.length,
                    itemBuilder: (context, index) {
                      final surah = _filteredSurahs[index];
                      return _buildSurahCard(context, surah);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahCard(BuildContext context, SurahInfo surah) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00C853).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _navigateToSurah(context, surah),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            child: Row(
              children: [
                // Surah Number
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00C853),
                        Color(0xFF4CAF50),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C853).withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${surah.number}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 15),
                
                // Surah Information
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Arabic Name
                      Text(
                        surah.arabicName,
                        style: GoogleFonts.amiriQuran(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      
                      // English Name and Details
                      Row(
                        children: [
                          Text(
                            surah.englishName,
                            style: const TextStyle(
                              color: Color(0xFF00C853),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: surah.placeColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: surah.placeColor.withOpacity(0.4),
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              surah.placeInArabic,
                              style: TextStyle(
                                color: surah.placeColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${surah.verseCount} آية',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 10),
                
                // Arrow Icon
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFF00C853),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}