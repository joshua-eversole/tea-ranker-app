import 'package:flutter/material.dart';

import '../l10n/chrome.dart';
import 'brewing_screen.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BrewingScreen(
      headline: tr(context, (l) => l.mapBrewing, 'Map is brewing.'),
      subhead: tr(
        context,
        (l) => l.mapBrewingSub,
        'Shop pins on a real map are next — your log stays private until then.',
      ),
    );
  }
}
