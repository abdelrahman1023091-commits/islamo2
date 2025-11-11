import 'package:daleel_elmouslim/models/azkar.dart';
import 'package:daleel_elmouslim/pages/azkar.dart';
import 'package:daleel_elmouslim/pages/azkar_details_page.dart'; // AzkarSessionPage
import 'package:daleel_elmouslim/pages/bottom_nav_bar_page.dart';
import 'package:daleel_elmouslim/utilies/app_routes.dart';
import 'package:daleel_elmouslim/widgets/nwaia_widget.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const BottomNavBarPage(),
        );

      case AppRoutes.azkar:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AzkarPage(),
        );

      case AppRoutes.azkarDetails: {
        final category = settings.arguments as AzkarCategory;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => AzkarDetailsPage(category: category),
        );
      }

      case AppRoutes.nwaia:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const NawaiaWidget(),
        );

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Page not found'),
            ),
          ),
        );
    }
  }
}
