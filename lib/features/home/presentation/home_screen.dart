import 'package:flutter/material.dart';

import '../data/sample_features.dart';
import 'feature_card.dart';

/// The first tab of the app: header, welcome message and feature cards.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = Theme.of(context).colorScheme.primary;
    // How much the user has enlarged text in Android settings.
    // We divide by 14 to turn "a scaled 14px font" into a plain multiplier.
    final textScaler = MediaQuery.textScalerOf(context);
    final isLargeText = textScaler.scale(14) / 14 > 1.1;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.auto_awesome_mosaic, color: accent),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'SnapSort',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
      // Lets the screen scroll on small phones or with large text sizes.
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Welcome section ---
            Text('Welcome to SnapSort', style: textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Organize your screenshots and give your photos a quick polish.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            // --- Feature cards ---
            GridView.builder(
              // The grid sits inside a scroll view, so it must not scroll
              // itself and must only take the height it needs.
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sampleFeatures.length,
              gridDelegate: isLargeText
                  // Large text: one wide column. Each card's height is the
                  // fixed parts (padding, icon, gaps = 92) plus room for a
                  // title and a two-line description, scaled with the text.
                  ? SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 1,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 92 + textScaler.scale(84),
                    )
                  // Normal text: unchanged two-column layout.
                  : const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.85,
                    ),
              itemBuilder: (context, index) {
                return FeatureCard(item: sampleFeatures[index]);
              },
            ),
          ],
        ),
      ),
    );
  }
}
