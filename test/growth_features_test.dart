import 'package:ecom_app/order/models/review_model.dart';
import 'package:ecom_app/products/models/product_model.dart';
import 'package:ecom_app/products/service/recently_viewed.dart';
import 'package:ecom_app/profile/views/invite_friends_screen.dart';
import 'package:ecom_app/retention/referral_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProductModel product(int id) => ProductModel.fromJson({
      'id': id,
      'category': {'id': 1, 'title': 'Bags'},
      'brand': {'id': 1, 'title': 'Brand'},
      'title': 'Item $id',
      'slug': 'item-$id',
      'stock': 3,
      'is_featured': false,
      'is_available': true,
      'original_price': '10.00',
      'rating': 4.0,
      'product_type': 'Men',
      'created_date': '2026-01-01T00:00:00Z',
      'modified_date': '2026-01-01T00:00:00Z',
    });

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    RecentlyViewed.reset();
  });

  test('recently viewed: newest first, no duplicates, capped, survives restart', () async {
    for (var i = 1; i <= 25; i++) {
      await RecentlyViewed.record(product(i));
    }
    await RecentlyViewed.record(product(20)); // viewed again moves to front
    expect(RecentlyViewed.items.first.id, 20);
    expect(RecentlyViewed.items.length, RecentlyViewed.max);
    expect(RecentlyViewed.items.where((p) => p.id == 20), hasLength(1));

    RecentlyViewed.reset();
    await RecentlyViewed.load();
    expect(RecentlyViewed.items.first.title, 'Item 20');
  });

  test('review photos are parsed', () {
    final review = ReviewModel.fromJson({
      'product': 1, 'subject': 'Nice', 'review': 'Good', 'rating': 5,
      'created_date': '2026-12-01T00:00:00Z', 'photos': ['https://x/1.jpg', 'https://x/2.jpg'],
    });
    expect(review.photos, hasLength(2));
  });

  test('invite message includes the code; referral info parses rewards', () {
    expect(InviteFriendsScreen.inviteMessage('Amaka', code: 'AMAKA7KQ2'),
        contains('Use my code AMAKA7KQ2'));
    final info = ReferralInfo.fromJson({
      'code': 'AMAKA7KQ2',
      'rewards': {'friend': '10% off their first order', 'you': r'$5.00 off'},
      'joined': 2, 'rewarded': 1, 'can_apply_code': false,
    });
    expect((info.joined, info.rewarded, info.yourReward), (2, 1, r'$5.00 off'));
  });

  test('a pending invite code is kept until the first sign-in', () async {
    await ReferralService.savePendingCode('  AMAKA7KQ2 ');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('pending_invite_code'), 'AMAKA7KQ2');
    await ReferralService.savePendingCode('');
    expect(prefs.getString('pending_invite_code'), isNull);
  });
}
