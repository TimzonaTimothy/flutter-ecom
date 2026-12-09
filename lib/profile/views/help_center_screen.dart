import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../base/res/app_info.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/app_routes.dart';
import '../../base/utils/snackbar.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

typedef _Faq = ({String question, String answer});

class _HelpCenterScreenState extends State<HelpCenterScreen>
    with SingleTickerProviderStateMixin {
  static const List<_Faq> faqs = [
    (
      question: "How do I track my order?",
      answer: "Go to Profile > My Orders and tap the order. You'll see each "
          "step from confirmed to delivered, and we notify you as it moves.",
    ),
    (
      question: "What payment methods can I use?",
      answer: "You can pay with Paystack, Flutterwave or Stripe, which "
          "cover cards, bank transfer and other local options.",
    ),
    (
      question: "My payment was interrupted. Will I be charged twice?",
      answer: "No. Open the order in My Orders and resume the payment. "
          "We check with the payment provider first, so a completed "
          "payment is never taken again.",
    ),
    (
      question: "What if an item is damaged, wrong or missing?",
      answer: "Open the order in My Orders and tap 'Get help with this "
          "order' within 7 days of delivery. You'll get a support "
          "reference number straight away.",
    ),
    (
      question: "Can I order something again?",
      answer: "Yes. In My Orders, use 'Buy Again' on a past order to add "
          "its items back to your cart. Check current prices before "
          "paying.",
    ),
    (
      question: "How do I save items for later?",
      answer: "Tap the heart on any product to add it to your Wishlist. "
          "You can find it in the bottom bar or under Profile.",
    ),
    (
      question: "How do I write a review?",
      answer: "Open the product and tap 'Write a Review' next to Customer "
          "Reviews. You can update your review at any time.",
    ),
    (
      question: "How do I change my delivery address?",
      answer: "Go to Profile > Shipping Addresses to add a new address or "
          "set your default.",
    ),
    (
      question: "I forgot my password.",
      answer: "On the sign-in screen or in Password Manager, tap 'Forgot "
          "Password?' and we'll email you a code to reset it.",
    ),
    (
      question: "How do I control notifications?",
      answer: "Go to Profile > Notifications to choose which updates you "
          "get, such as order updates or wishlist price drops.",
    ),
  ];

  late final TabController _tabController =
      TabController(length: 2, vsync: this);
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<_Faq> get _filteredFaqs {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return faqs;
    return faqs
        .where((f) =>
            f.question.toLowerCase().contains(q) ||
            f.answer.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _launch(Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication)
        .catchError((_) => false);
    if (!ok) showFailureSnackbar("Couldn't open that app");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        backgroundColor: AppStyles.bgColor,
        elevation: 0,
        title: Text("Help Center", style: AppStyles.headLineStyle2),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: Get.back,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _query = value);
                if (_tabController.index != 0) _tabController.animateTo(0);
              },
              textInputAction: TextInputAction.search,
              style: AppStyles.textStyle.copyWith(color: AppStyles.textColor),
              decoration: InputDecoration(
                hintText: "Search help topics",
                hintStyle: AppStyles.textStyle
                    .copyWith(color: AppStyles.textColor.withValues(alpha: .6)),
                prefixIcon: Icon(Icons.search, color: AppStyles.primaryColor),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      BorderSide(color: AppStyles.primaryColor, width: .5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: AppStyles.primaryColor),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          TabBar(
            controller: _tabController,
            indicatorColor: AppStyles.primaryColor,
            labelColor: AppStyles.primaryColor,
            unselectedLabelColor: AppStyles.greColor,
            labelStyle: AppStyles.headLineStyle3,
            tabs: const [Tab(text: "FAQ"), Tab(text: "Contact Us")],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildFaqs(), _buildContact()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqs() {
    final items = _filteredFaqs;
    if (items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(32),
        children: [
          Icon(Icons.search_off, size: 56, color: AppStyles.whiteSmokeColor),
          const SizedBox(height: 12),
          Text('No answers for "$_query"',
              textAlign: TextAlign.center, style: AppStyles.headLineStyle3),
          const SizedBox(height: 6),
          Text('Try another word, or contact us.',
              textAlign: TextAlign.center,
              style: AppStyles.textStyle.copyWith(color: AppStyles.greColor)),
          TextButton(
            onPressed: () => _tabController.animateTo(1),
            child: Text('Contact us',
                style: TextStyle(color: AppStyles.primaryColor)),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          elevation: 0,
          color: AppStyles.whiteColor,
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            // Expand automatically when searching so the match is visible.
            key: ValueKey('${item.question}|${_query.isNotEmpty}'),
            initiallyExpanded: _query.isNotEmpty && items.length <= 3,
            shape: const Border(),
            title: Text(item.question, style: AppStyles.headLineStyle3),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(item.answer, style: AppStyles.textStyle)],
          ),
        );
      },
    );
  }

  Widget _buildContact() {
    final channels = <Widget>[
      if (AppInfo.supportWhatsApp.isNotEmpty)
        _ContactTile(
          icon: Icons.chat_rounded,
          title: 'WhatsApp',
          subtitle: '+${AppInfo.supportWhatsApp}',
          onTap: () =>
              _launch(Uri.parse('https://wa.me/${AppInfo.supportWhatsApp}')),
        ),
      if (AppInfo.supportPhone.isNotEmpty)
        _ContactTile(
          icon: Icons.call_outlined,
          title: 'Call us',
          subtitle: AppInfo.supportPhone,
          onTap: () => _launch(Uri(scheme: 'tel', path: AppInfo.supportPhone)),
        ),
      if (AppInfo.supportEmail.isNotEmpty)
        _ContactTile(
          icon: Icons.mail_outline,
          title: 'Email',
          subtitle: AppInfo.supportEmail,
          onTap: () => _launch(Uri(
            scheme: 'mailto',
            path: AppInfo.supportEmail,
            query: 'subject=${Uri.encodeComponent('${AppInfo.name} support')}',
          )),
        ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ContactTile(
          icon: Icons.receipt_long_outlined,
          title: 'Help with an order',
          subtitle: "Open the order and tap 'Get help with this order'. "
              "You'll get a support reference straight away.",
          onTap: () => Get.toNamed(RouteNames.orders),
        ),
        _ContactTile(
          icon: Icons.location_on_outlined,
          title: 'Delivery address',
          subtitle: 'Add or change where your orders go.',
          onTap: () => Get.toNamed(RouteNames.addresses),
        ),
        _ContactTile(
          icon: Icons.lock_reset,
          title: 'Account & password',
          subtitle: 'Change or reset your password.',
          onTap: () => Get.toNamed(RouteNames.passwordManager),
        ),
        if (channels.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
            child: Text('Reach us directly',
                style: AppStyles.textStyle
                    .copyWith(color: AppStyles.greColor, fontSize: 13)),
          ),
          ...channels,
        ],
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppStyles.whiteColor,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Icon(icon, color: AppStyles.primaryColor),
        title: Text(title, style: AppStyles.headLineStyle3),
        subtitle: Text(subtitle,
            style: AppStyles.textStyle.copyWith(color: AppStyles.greColor)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
