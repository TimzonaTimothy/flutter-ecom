import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/app_info.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/app_routes.dart';

class LegalSection {
  const LegalSection(this.title, this.points);
  final String title;
  final List<String> points;
}

/// Shared layout for Privacy Policy and Terms & Conditions.
class LegalPage extends StatelessWidget {
  const LegalPage({
    super.key,
    required this.title,
    required this.effectiveDate,
    required this.intro,
    required this.sections,
  });

  final String title;
  final String effectiveDate;
  final String intro;
  final List<LegalSection> sections;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        backgroundColor: AppStyles.bgColor,
        elevation: 0,
        title: Text(title, style: AppStyles.headLineStyle2),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: Get.back,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          Text('Effective $effectiveDate',
              style: AppStyles.textStyle.copyWith(color: AppStyles.greColor)),
          const SizedBox(height: 12),
          Text(intro, style: AppStyles.textStyle.copyWith(fontSize: 16)),
          for (final (i, section) in sections.indexed) ...[
            const SizedBox(height: 22),
            Text(
              '${i + 1}. ${section.title}',
              style: AppStyles.headLineStyle3
                  .copyWith(color: AppStyles.primaryColor),
            ),
            for (final point in section.points)
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(
                      child: Text(point,
                          style: AppStyles.textStyle.copyWith(fontSize: 15)),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 26),
          Text(
            'Questions? Reach us any time from the Help Center.',
            style: AppStyles.textStyle.copyWith(fontSize: 15),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => Get.toNamed(RouteNames.helpCenter),
              child: Text('Open Help Center',
                  style: TextStyle(color: AppStyles.primaryColor)),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text('© ${DateTime.now().year} ${AppInfo.name}',
                style: TextStyle(color: Colors.grey[600])),
          ),
        ],
      ),
    );
  }
}
