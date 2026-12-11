import 'package:get/get.dart';
import '../../order/views/track_order_screen.dart';
import '../../products/views/product_detail.dart';

bool openNotificationDestination(Map<String, dynamic> data) {
  final type = data['notification_type']?.toString() ?? '';
  final productId = int.tryParse('${data['product_id'] ?? ''}');
  final orderId = int.tryParse('${data['order_id'] ?? ''}');
  if (type.startsWith('wishlist_') && productId != null) {
    Get.to(() => ProductDetail(productId: productId));
    return true;
  }
  if ((type.startsWith('order_') ||
          type == 'delivery_followup' ||
          type == 'return_update') &&
      orderId != null) {
    Get.to(() => TrackOrderPage(orderId: orderId));
    return true;
  }
  return false;
}
