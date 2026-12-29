import 'package:flutter/material.dart';
import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/profile.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/profile_reviews_section.dart';

class ReviewsListScreen extends StatelessWidget {
  final UserProfile profile;
  final bool isOwnProfile;
  final List<CatalogItem> catalogItems;

  const ReviewsListScreen({
    super.key,
    required this.profile,
    required this.isOwnProfile,
    this.catalogItems = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BarqodyChrome.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            const BarqodyTitleBar(title: 'Reviews'),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: ProfileReviewsSection(
                        profile: profile,
                        isOwnProfile: isOwnProfile,
                        catalogItems: catalogItems,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
