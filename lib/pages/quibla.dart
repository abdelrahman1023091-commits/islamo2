import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';

// Custom painter for arrow tip
class ArrowTipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00C853)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class QiblaCompass extends StatefulWidget {
  const QiblaCompass({super.key});

  @override
  State<QiblaCompass> createState() => _QiblaCompassState();
}

class _QiblaCompassState extends State<QiblaCompass>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  double? _qiblaDirection;
  double _currentHeading = 0;
  Position? _currentPosition;
  bool _isLoading = true;
  String _statusMessage = 'جاري تحديد الموقع...';
  
  late AnimationController _animationController;
  StreamSubscription<CompassEvent>? _compassSubscription;
  Timer? _initTimer;
  
  // Kaaba coordinates
  static const double kaabaLatitude = 21.4225;
  static const double kaabaLongitude = 39.8262;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    // Use a timer to ensure mounted check
    _initTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) {
        _initializeCompass();
      }
    });
  }

  @override
  void dispose() {
    _initTimer?.cancel();
    _compassSubscription?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _safeSetState(VoidCallback callback) {
    if (mounted) {
      setState(callback);
    }
  }

  Future<void> _initializeCompass() async {
    if (!mounted) return;
    
    try {
      // Request permissions
      await _requestPermissions();
      
      if (!mounted) return;
      
      // Get location and calculate qibla
      await _getCurrentLocation();
      
      if (!mounted) return;
      
      // Start compass listening
      _listenToCompass();
    } catch (e) {
      _safeSetState(() {
        _statusMessage = 'خطأ في التهيئة: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _requestPermissions() async {
    if (!mounted) return;
    
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled && mounted) {
        _safeSetState(() {
          _statusMessage = 'يرجى تفعيل خدمات الموقع';
          _isLoading = false;
        });
        return;
      }

      // Request location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (!mounted) return;

      if (permission == LocationPermission.deniedForever) {
        _safeSetState(() {
          _statusMessage = 'يرجى تفعيل إذن الموقع من الإعدادات';
          _isLoading = false;
        });
        return;
      }

      if (permission == LocationPermission.denied) {
        _safeSetState(() {
          _statusMessage = 'إذن الموقع مرفوض';
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      _safeSetState(() {
        _statusMessage = 'خطأ في طلب الأذونات';
        _isLoading = false;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    if (!mounted) return;
    
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      ).timeout(
        const Duration(seconds: 20),
        onTimeout: () async {
          // Fallback to last known position
          Position? lastKnown = await Geolocator.getLastKnownPosition();
          if (lastKnown != null) {
            return lastKnown;
          }
          throw TimeoutException('Location timeout', const Duration(seconds: 20));
        },
      );
      
      if (!mounted) return;
      
      _safeSetState(() {
        _currentPosition = position;
        _qiblaDirection = _calculateQiblaDirection(
          position.latitude,
          position.longitude,
        );
        _isLoading = false;
        _statusMessage = 'تم تحديد اتجاه القبلة';
      });
      
      if (mounted && !_animationController.isCompleted) {
        _animationController.forward();
      }
    } catch (e) {
      _safeSetState(() {
        _statusMessage = 'خطأ في تحديد الموقع';
        _isLoading = false;
      });
      
      if (mounted) {
        _showRetryDialog();
      }
    }
  }

  void _listenToCompass() {
    if (!mounted) return;
    
    _compassSubscription?.cancel();
    _compassSubscription = FlutterCompass.events?.listen(
      (CompassEvent event) {
        if (event.heading != null) {
          _safeSetState(() {
            _currentHeading = event.heading!;
          });
        }
      },
      onError: (error) {
        _safeSetState(() {
          _statusMessage = 'خطأ في البوصلة';
        });
      },
    );
  }

  void _showRetryDialog() {
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2D5A3D),
          title: const Text(
            'خطأ في الموقع',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'لا يمكن تحديد موقعك الحالي. يرجى التأكد من:\n• تفعيل GPS\n• تفعيل إذن الموقع\n• الاتصال بالإنترنت',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'إلغاء',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _safeSetState(() {
                  _isLoading = true;
                  _statusMessage = 'جاري إعادة المحاولة...';
                });
                _initializeCompass();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
              ),
              child: const Text('إعادة المحاولة'),
            ),
          ],
        );
      },
    );
  }

  double _calculateQiblaDirection(double userLat, double userLon) {
    // Convert degrees to radians
    double userLatRad = _degreesToRadians(userLat);
    double userLonRad = _degreesToRadians(userLon);
    double kaabaLatRad = _degreesToRadians(kaabaLatitude);
    double kaabaLonRad = _degreesToRadians(kaabaLongitude);

    // Calculate the difference in longitude
    double deltaLon = kaabaLonRad - userLonRad;

    // Calculate the qibla direction using the formula
    double x = sin(deltaLon) * cos(kaabaLatRad);
    double y = cos(userLatRad) * sin(kaabaLatRad) - 
               sin(userLatRad) * cos(kaabaLatRad) * cos(deltaLon);

    double qiblaRad = atan2(x, y);
    double qiblaDegrees = _radiansToDegrees(qiblaRad);

    // Normalize to 0-360 degrees
    return (qiblaDegrees + 360) % 360;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  double _radiansToDegrees(double radians) {
    return radians * 180 / pi;
  }

  // Arrow direction calculation
  double get _qiblaAngle {
    if (_qiblaDirection == null) return 0;
    return ((_qiblaDirection! - _currentHeading) + 180) * pi / 180;
  }

  // Responsive size getters
  double _getCompassSize(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final minDimension = min(screenSize.width, screenSize.height);
    
    if (minDimension < 360) {
      return minDimension * 0.7; // Small phones
    } else if (minDimension < 600) {
      return minDimension * 0.75; // Regular phones
    } else if (minDimension < 900) {
      return minDimension * 0.6; // Tablets in portrait
    } else {
      return minDimension * 0.5; // Large tablets/landscape
    }
  }

  double _getHeaderFontSize(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return 22;
    if (screenWidth < 400) return 24;
    if (screenWidth < 600) return 28;
    return 32;
  }

  double _getBodyFontSize(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return 14;
    if (screenWidth < 400) return 15;
    if (screenWidth < 600) return 16;
    return 18;
  }

  double _getVerseFontSize(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return 16;
    if (screenWidth < 400) return 17;
    if (screenWidth < 600) return 18;
    return 20;
  }

  EdgeInsets _getContainerPadding(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return const EdgeInsets.all(12);
    if (screenWidth < 600) return const EdgeInsets.all(16);
    return const EdgeInsets.all(20);
  }

  EdgeInsets _getContainerMargin(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return const EdgeInsets.symmetric(horizontal: 8);
    if (screenWidth < 600) return const EdgeInsets.symmetric(horizontal: 10);
    return const EdgeInsets.symmetric(horizontal: 16);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    
    final screenHeight = MediaQuery.of(context).size.height;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: SafeArea(
        child: isLandscape ? _buildLandscapeLayout(context) : _buildPortraitLayout(context),
      ),
    );
  }

  Widget _buildPortraitLayout(BuildContext context) {
    return Column(
      children: [
        // Header with Quranic verse
        _buildHeader(context),
        
        // Compass
        Expanded(
          child: Center(
            child: _isLoading
                ? _buildLoadingWidget(context)
                : _buildCompass(context),
          ),
        ),
        
        // Location info
        if (_currentPosition != null)
          _buildLocationInfo(context),
      ],
    );
  }

  Widget _buildLandscapeLayout(BuildContext context) {
    return Row(
      children: [
        // Left side - Header and Location info
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              if (_currentPosition != null)
                Expanded(child: _buildLocationInfo(context)),
            ],
          ),
        ),
        
        // Right side - Compass
        Expanded(
          flex: 1,
          child: Center(
            child: _isLoading
                ? _buildLoadingWidget(context)
                : _buildCompass(context),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: _getContainerPadding(context),
      margin: _getContainerMargin(context),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00C853).withOpacity(0.2),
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
      child: Column(
        children: [
          // Islamic geometric pattern
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
          SizedBox(height: MediaQuery.of(context).size.width < 360 ? 10 : 15),
          Text(
            'بوصلة القبلة',
            style: TextStyle(
              color: Colors.white,
              fontSize: _getHeaderFontSize(context),
              fontWeight: FontWeight.bold,
              fontFamily: 'Arial',
            ),
          ),
          SizedBox(height: MediaQuery.of(context).size.width < 360 ? 8 : 12),
          // Quranic verse
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color(0xFF00C853).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              'فَوَلِّ وَجْهَكَ شَطْرَ الْمَسْجِدِ الْحَرَامِ',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF00C853),
                fontSize: _getVerseFontSize(context),
                fontWeight: FontWeight.w600,
                height: 1.5,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _statusMessage,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: _getBodyFontSize(context),
            ),
          ),
          // Islamic decorative pattern
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(
          color: Color(0xFF00C853),
        ),
        const SizedBox(height: 20),
        Text(
          _statusMessage,
          style: TextStyle(
            color: Colors.white,
            fontSize: _getBodyFontSize(context),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationInfo(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    
    return Container(
      padding: _getContainerPadding(context),
      margin: isLandscape 
          ? EdgeInsets.all(MediaQuery.of(context).size.width < 600 ? 10 : 20)
          : EdgeInsets.all(MediaQuery.of(context).size.width < 360 ? 10 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.15),
            Colors.white.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00C853).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Islamic decorative header
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 2,
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.location_on,
                color: Color(0xFF00C853),
                size: 20,
              ),
              const SizedBox(width: 10),
              Container(
                width: 30,
                height: 2,
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _buildLocationRow('خط العرض:', '${_currentPosition!.latitude.toStringAsFixed(4)}°', context),
          const SizedBox(height: 12),
          _buildLocationRow('خط الطول:', '${_currentPosition!.longitude.toStringAsFixed(4)}°', context),
          if (_qiblaDirection != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'اتجاه القبلة:',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _getBodyFontSize(context),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C853).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF00C853),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${_qiblaDirection!.toStringAsFixed(1)}°',
                    style: TextStyle(
                      color: const Color(0xFF00C853),
                      fontSize: _getBodyFontSize(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationRow(String label, String value, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: _getBodyFontSize(context),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: const Color(0xFF00C853),
            fontSize: _getBodyFontSize(context),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildCompass(BuildContext context) {
    final compassSize = _getCompassSize(context);
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Scale factors based on compass size
    final scaleFactor = compassSize / 280;
    final outerRingSize = compassSize + 20;
    final middleRingSize = compassSize;
    final innerRingSize = compassSize - 20;
    final centerRingSize = compassSize - 40;
    
    // Responsive text size for directions
    final directionFontSize = screenWidth < 360 ? 12.0 : screenWidth < 600 ? 14.0 : 16.0;
    
    // Responsive sizes for pointer elements
    final arrowSize = (20 * scaleFactor).clamp(15.0, 25.0);
    final pointerWidth = (6 * scaleFactor).clamp(4.0, 8.0);
    final pointerHeight = (70 * scaleFactor).clamp(50.0, 90.0);
    final kaabaIconSize = (24 * scaleFactor).clamp(18.0, 30.0);
    final centerDotSize = (20 * scaleFactor).clamp(16.0, 24.0);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer decorative ring
            Container(
              width: outerRingSize,
              height: outerRingSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF00C853).withOpacity(0.4),
                  width: 3,
                ),
              ),
            ),
            
            // Middle decorative ring
            Container(
              width: middleRingSize,
              height: middleRingSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
            ),
            
            // Outer circle
            Container(
              width: innerRingSize,
              height: innerRingSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFF00C853).withOpacity(0.1),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
            ),
            
            // Inner circle
            Container(
              width: centerRingSize,
              height: centerRingSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
            ),
            
            // Direction markers
            ...List.generate(4, (index) {
              final angle = index * pi / 2;
              final directions = ['شمال', 'شرق', 'جنوب', 'غرب'];
              final offset = -(compassSize / 2 - 30);
              
              return Transform.rotate(
                angle: angle + _currentHeading * pi / 180,
                child: Transform.translate(
                  offset: Offset(0, offset),
                  child: Transform.rotate(
                    angle: -angle - _currentHeading * pi / 180,
                    child: Text(
                      directions[index],
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: directionFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }),
            
            // Qibla pointer with enhanced design
            if (_qiblaDirection != null)
              Transform.rotate(
                angle: _qiblaAngle,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Arrow tip
                    Container(
                      width: 0,
                      height: 0,
                      decoration: const BoxDecoration(),
                      child: CustomPaint(
                        size: Size(arrowSize, arrowSize),
                        painter: ArrowTipPainter(),
                      ),
                    ),
                    // Main pointer line
                    Container(
                      width: pointerWidth,
                      height: pointerHeight,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF00C853),
                            Color(0xFF4CAF50),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(pointerWidth / 2)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00C853).withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    // Kaaba icon
                    Container(
                      width: kaabaIconSize,
                      height: kaabaIconSize,
                      decoration: BoxDecoration(
                        gradient: const RadialGradient(
                          colors: [
                            Color(0xFF00C853),
                            Color(0xFF2E7D32),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: kaabaIconSize * 0.75,
                      ),
                    ),
                  ],
                ),
              ),
            
            // Center dot with Islamic design
            Container(
              width: centerDotSize,
              height: centerDotSize,
              decoration: BoxDecoration(
                gradient: const RadialGradient(
                  colors: [
                    Color(0xFF00C853),
                    Color(0xFF2E7D32),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00C853).withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: centerDotSize * 0.4,
                  height: centerDotSize * 0.4,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            
            // Islamic decorations around the compass
            ...List.generate(8, (index) {
              final angle = index * pi / 4;
              final decorationOffset = -(compassSize / 2 - 10);
              final decorationSize = (8 * scaleFactor).clamp(6.0, 10.0);
              
              return Transform.rotate(
                angle: angle,
                child: Transform.translate(
                  offset: Offset(0, decorationOffset),
                  child: Transform.rotate(
                    angle: -angle,
                    child: Container(
                      width: decorationSize,
                      height: decorationSize,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C853).withOpacity(0.6),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              );
            }),
            
            // Kaaba text moved to top (north)
            Positioned(
              top: MediaQuery.of(context).orientation == Orientation.landscape ? 20 : 40,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth < 360 ? 12 : 16,
                  vertical: screenWidth < 360 ? 6 : 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'الكعبة المشرفة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth < 360 ? 14 : screenWidth < 600 ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}