import 'package:daleel_elmouslim/models/nwaia_model.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class NwaiaDetailsPage extends StatefulWidget {
  final nwaiaCategory category;

  const NwaiaDetailsPage({
    super.key,
    required this.category,
  });

  @override
  State<NwaiaDetailsPage> createState() => _NwaiaDetailsPageState();
}

class _NwaiaDetailsPageState extends State<NwaiaDetailsPage>
    with TickerProviderStateMixin {
  int currentZikrIndex = 0;
  int currentCount = 0;
  late AnimationController _counterAnimationController;
  late AnimationController _progressAnimationController;
  late Animation<double> _counterAnimation;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _counterAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _counterAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _counterAnimationController,
      curve: Curves.elasticOut,
    ));
    
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressAnimationController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _counterAnimationController.dispose();
    _progressAnimationController.dispose();
    super.dispose();
  }

  void _onTap() {
    final currentZikr = widget.category.azkar[currentZikrIndex];
    
    if (currentCount < currentZikr.repeatCount) {
      // زيادة العداد
      setState(() {
        currentCount++;
      });
      
      // تحريك العداد
      _counterAnimationController.forward().then((_) {
        _counterAnimationController.reverse();
      });
    }
    
    // إذا انتهينا من الذكر الحالي
    if (currentCount >= currentZikr.repeatCount) {
      // الانتقال للذكر التالي تلقائياً
      if (currentZikrIndex < widget.category.azkar.length - 1) {
        Future.delayed(const Duration(milliseconds: 500), () {
          setState(() {
            currentZikrIndex++;
            currentCount = 0;
          });
          
          // تحريك شريط التقدم
          _progressAnimationController.forward().then((_) {
            _progressAnimationController.reverse();
          });
        });
      } else {
        // انتهاء جميع الأذكار
        _showCompletionDialog();
      }
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0D1B2A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: const Color(0xFF00C853).withOpacity(0.3),
              width: 2,
            ),
          ),
          content: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // أيقونة النجاح
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00C853), Color(0xFF4CAF50)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C853).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                
                const Text(
                  'مبروك! 🎉',
                  style: TextStyle(
                    color: Color(0xFF00C853),
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                
                Text(
                  'لقد أكملت ${widget.category.name}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                
                const Text(
                  'جعله الله في ميزان حسناتك',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 25),
                
                // الأزرار
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: const Text(
                            'الرئيسية',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          setState(() {
                            currentZikrIndex = 0;
                            currentCount = 0;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00C853), Color(0xFF4CAF50)],
                            ),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00C853).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            'إعادة البدء',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _previousZikr() {
    if (currentZikrIndex > 0) {
      setState(() {
        currentZikrIndex--;
        currentCount = 0;
      });
    }
  }

  void _nextZikr() {
    if (currentZikrIndex < widget.category.azkar.length - 1) {
      setState(() {
        currentZikrIndex++;
        currentCount = 0;
      });
    }
  }

  Widget _buildIslamicPattern() {
    final currentZikr = widget.category.azkar[currentZikrIndex];
    
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00C853).withOpacity(0.1),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // الدائرة الخارجية للزخرفة الإسلامية
          CustomPaint(
            size: const Size(120, 120),
            painter: IslamicPatternPainter(),
          ),
          
          // العداد في المنتصف
          AnimatedBuilder(
            animation: _counterAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _counterAnimation.value,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0D1B2A),
                    border: Border.all(
                      color: const Color(0xFF00C853),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$currentCount',
                        style: const TextStyle(
                          color: Color(0xFF00C853),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        width: 20,
                        height: 1,
                        color: const Color(0xFF00C853),
                        margin: const EdgeInsets.symmetric(vertical: 2),
                      ),
                      Text(
                        '${currentZikr.repeatCount}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentZikr = widget.category.azkar[currentZikrIndex];
    final totalProgress = (currentZikrIndex + 1) / widget.category.azkar.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: SafeArea(
        child: Column(
          children: [
            // شريط العلوي مع الأزرار
            Container(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.headphones, color: Colors.white70),
                    onPressed: () {
                      // وظيفة الصوت
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.book, color: Colors.white70),
                    onPressed: () {
                      // وظيفة القراءة
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.timelapse, color: Color(0xFF00C853)),
                    onPressed: () {
                      // وظيفة المؤقت
                    },
                  ),
                ],
              ),
            ),

            // اسم الفئة
            Text(
              widget.category.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),

            // النص الرئيسي للذكر
            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF00C853).withOpacity(0.1),
                      Colors.transparent,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF00C853).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        currentZikr.text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          height: 1.8,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C853).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: const Color(0xFF00C853).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          currentZikr.source,
                          style: const TextStyle(
                            color: Color(0xFF00C853),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // العداد الإسلامي
            GestureDetector(
              onTap: _onTap,
              child: _buildIslamicPattern(),
            ),

            const SizedBox(height: 30),

            // التقدم العام
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _previousZikr,
                    child: Icon(
                      Icons.arrow_back_ios,
                      color: currentZikrIndex > 0 
                        ? Colors.white 
                        : Colors.white30,
                      size: 24,
                    ),
                  ),
                  Text(
                    '${currentZikrIndex + 1}/${widget.category.azkar.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: _nextZikr,
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: currentZikrIndex < widget.category.azkar.length - 1 
                        ? Colors.white 
                        : Colors.white30,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// رسام الزخرفة الإسلامية
class IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00C853).withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // الدائرة الخارجية
    canvas.drawCircle(center, radius, paint);

    // النجوم الإسلامية
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30) * math.pi / 180;
      final x = center.dx + (radius - 10) * math.cos(angle);
      final y = center.dy + (radius - 10) * math.sin(angle);
      
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 3, paint);
      paint.style = PaintingStyle.stroke;
    }
    
    // الخطوط الداخلية
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45) * math.pi / 180;
      final startX = center.dx + (radius - 25) * math.cos(angle);
      final startY = center.dy + (radius - 25) * math.sin(angle);
      final endX = center.dx + (radius - 35) * math.cos(angle);
      final endY = center.dy + (radius - 35) * math.sin(angle);
      
      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}