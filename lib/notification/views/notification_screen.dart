import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../../order/views/review_screen.dart';
import '../controllers/notification_controller.dart';
import '../models/notification_models.dart';
import '../service/notification_navigation.dart';




// class NotificationScreen extends StatelessWidget {
//   const NotificationScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.put(NotificationController());
//     final screenWidth = MediaQuery.of(context).size.width;
//     final textScaleFactor = screenWidth < 400 ? 0.9 : 1.0;

//     return Scaffold(
//       backgroundColor: AppStyles.bgColor,
//       appBar: AppBar(
//         backgroundColor: AppStyles.bgColor,
//         elevation: 0,
//         title: Text("Notifications"),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppStyles.ink),
//           onPressed: () {
//             try {
//               Get.back();
//             } catch (e) {
//               print('Error navigating back: $e');
//               Navigator.of(context).pop();
//             }
//           },
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16),
//             child: Obx(() {
//               final count = controller.unreadCount.value;
//               return Visibility(
//                 visible: count > 0,
//                 child: Chip(
//                   shape: const RoundedRectangleBorder(
//                     borderRadius: BorderRadius.all(Radius.circular(AppStyles.radiusMd)),
//                     side: BorderSide.none,
//                   ),
//                   label: Text(
//                     "$count NEW",
//                     style: const TextStyle(color: Colors.white),
//                     textScaler: TextScaler.linear(textScaleFactor),
//                   ),
//                   backgroundColor: AppStyles.primaryColor,
//                   elevation: 0,
//                 ),
//               );
//             }),
//           ),
//         ],
//       ),
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return Center(
//             child: CircularProgressIndicator(),
//           );
//         }

//         final groupedNotifications = controller.getGroupedNotifications();
//         if (groupedNotifications.isEmpty) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.notifications_none,
//                   size: 64,
//                   color: AppStyles.inkSecondary,
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   'No notifications',
//                   style: AppStyles.headLineStyle4.copyWith(
//                     color: AppStyles.inkSecondary,
//                     fontWeight: FontWeight.w600,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ],
//             ),
//           );
//         }

//         return ListView(
//           padding: const EdgeInsets.all(16),
//           children: groupedNotifications.entries.map((entry) {
//             return _buildSection(context, entry.key, entry.value, controller);
//           }).toList(),
//         );
//       }),
//     );
//   }

//   Widget _buildSection(
//     BuildContext context,
//     String title,
//     List<NotificationModel> notifications,
//     NotificationController controller,
//   ) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final textScaleFactor = screenWidth < 400 ? 0.9 : 1.0;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               title,
//               style: AppStyles.headLineStyle3.copyWith(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 14 * textScaleFactor,
//               ),
//             ),
//             const Spacer(),
//             if (notifications.any((n) => !n.isRead))
//               GestureDetector(
//                 onTap: () async {
//                   await controller.markAllAsRead();
//                 },
//                 child: Text(
//                   "Mark all as read",
//                   style: AppStyles.headLineStyle3.copyWith(
//                     color: AppStyles.ink,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14 * textScaleFactor,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         const SizedBox(height: 8),
//         ...notifications.map((notification) => _buildNotificationTile(context, notification, controller)),
//       ],
//     );
//   }

//   Widget _buildNotificationTile(
//     BuildContext context,
//     NotificationModel notification,
//     NotificationController controller,
//   ) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final textScaleFactor = screenWidth < 400 ? 0.9 : 1.0;

//     return GestureDetector(
//       onTap: () async {
//         if (!notification.isRead) {
//           await controller.markAsRead(notification.id);
//           if (notification.title.toLowerCase().contains('review')) {
//             Get.to(() => LeaveReviewPage(orderId: notification.orderId));
//           }
//         }
//       },
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 8),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: notification.isRead ? AppStyles.whiteColor.withOpacity(0.7) : AppStyles.greColor.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(AppStyles.radiusMd),
//         ),
//         child: Row(
//           children: [
//             CircleAvatar(
//               radius: 24,
//               backgroundColor: AppStyles.surfaceSunken,
//               child: Icon(
//                 _getIconForNotification(notification.title),
//                 color: AppStyles.ink,
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           notification.title,
//                           style: AppStyles.headLineStyle4.copyWith(
//                             color: notification.isRead ? AppStyles.blackColor.withOpacity(0.6) : AppStyles.blackColor,
//                             fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       Text(
//                         notification.getFormattedTime(),
//                         style: AppStyles.headLineStyle4.copyWith(
//                           color: notification.isRead ? AppStyles.inkSecondary : AppStyles.blackColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     notification.message,
//                     style: AppStyles.textStyle.copyWith(
//                       color: notification.isRead ? AppStyles.inkSecondary : AppStyles.blackColor,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   IconData _getIconForNotification(String title) {
//     final lowerTitle = title.toLowerCase();
//     if (lowerTitle.contains('shipped')) {
//       return Icons.local_shipping;
//     } else if (lowerTitle.contains('sale')) {
//       return Icons.flash_on;
//     } else if (lowerTitle.contains('review')) {
//       return Icons.star_border;
//     } else {
//       return Icons.notifications;
//     }
//   }
// }

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationController());
    final screenWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = screenWidth < 400 ? 0.9 : 1.0;

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: Text("Notifications"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppStyles.ink),
          onPressed: () {
            try {
              Get.back();
            } catch (e) {
              print('Error navigating back: $e');
              Navigator.of(context).pop();
            }
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(() {
              final count = controller.unreadCount.value;
              return Visibility(
                visible: count > 0,
                child: Chip(
                  shape: const StadiumBorder(side: BorderSide.none),
                  label: Text(
                    "$count NEW",
                    style: const TextStyle(
                        color: AppStyles.ink, fontWeight: FontWeight.w700),
                    textScaler: TextScaler.linear(textScaleFactor),
                  ),
                  backgroundColor: AppStyles.primaryColor,
                ),
              );
            }),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(),
          );
        }

        final groupedNotifications = controller.getGroupedNotifications();
        if (groupedNotifications.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.fetchNotifications,
            color: AppStyles.ink,
            backgroundColor: AppStyles.bgColor,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height - kToolbarHeight - kBottomNavigationBarHeight,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: AppStyles.inkSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notifications',
                        style: AppStyles.headLineStyle4.copyWith(
                          color: AppStyles.inkSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchNotifications,
          color: AppStyles.ink,
          backgroundColor: AppStyles.bgColor,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: groupedNotifications.entries.map((entry) {
              return _buildSection(context, entry.key, entry.value, controller);
            }).toList(),
          ),
        );
      }),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<NotificationModel> notifications,
    NotificationController controller,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = screenWidth < 400 ? 0.9 : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: AppStyles.headLineStyle3.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 14 * textScaleFactor,
              ),
            ),
            const Spacer(),
            if (notifications.any((n) => !n.isRead))
              GestureDetector(
                onTap: () async {
                  await controller.markAllAsRead();
                },
                child: Text(
                  "Mark all as read",
                  style: AppStyles.headLineStyle3.copyWith(
                    color: AppStyles.ink,
                    fontWeight: FontWeight.bold,
                    fontSize: 14 * textScaleFactor,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...notifications.map((notification) => _buildNotificationTile(context, notification, controller)),
      ],
    );
  }

  // Widget _buildNotificationTile(
  //   BuildContext context,
  //   NotificationModel notification,
  //   NotificationController controller,
  // ) {
  //   final screenWidth = MediaQuery.of(context).size.width;
  //   final textScaleFactor = screenWidth < 400 ? 0.9 : 1.0;

  //   return GestureDetector(
  //     // onTap: () async {
  //     //   if (!notification.isRead.value) {
  //     //     await controller.markAsRead(notification.id);
  //     //     if (notification.title.toLowerCase().contains('review')) {
  //     //       Get.to(() => LeaveReviewPage(orderId: notification.orderId));
  //     //     }
  //     //   }
  //     // },
  //     child: Container(
  //       margin: const EdgeInsets.symmetric(vertical: 8),
  //       padding: const EdgeInsets.all(12),
  //       decoration: BoxDecoration(
  //         // color: notification.isRead.value ? AppStyles.whiteColor.withOpacity(0.7) : AppStyles.greColor.withOpacity(0.1),
  //         borderRadius: BorderRadius.circular(AppStyles.radiusMd),
  //       ),
  //       child: Row(
  //         children: [
  //           CircleAvatar(
  //             radius: 24,
  //             backgroundColor: AppStyles.surfaceSunken,
  //             child: Icon(
  //               _getIconForNotification(notification.title),
  //               color: AppStyles.ink,
  //             ),
  //           ),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Row(
  //                   children: [
  //                     Expanded(
  //                       child: Text(
  //                         notification.title,
  //                         style: AppStyles.headLineStyle4.copyWith(
  //                           // color: notification.isRead.value ? AppStyles.blackColor.withOpacity(0.6) : AppStyles.blackColor,
  //                           // fontWeight: notification.isRead.value ? FontWeight.normal : FontWeight.bold,
  //                         ),
  //                       ),
  //                     ),
  //                     Text(
  //                       notification.getFormattedTime(),
  //                       style: AppStyles.headLineStyle4.copyWith(
  //                         // color: notification.isRead.value ? AppStyles.inkSecondary : AppStyles.blackColor,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 4),
  //                 Text(
  //                   notification.message,
  //                   style: AppStyles.textStyle.copyWith(
  //                     // color: notification.isRead.value ? AppStyles.inkSecondary : AppStyles.blackColor,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }


  
  Widget _buildNotificationTile(
    BuildContext context,
    NotificationModel notification,
    NotificationController controller,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = screenWidth < 400 ? 0.9 : 1.0;

    return GestureDetector(
      onTap: () async {
        if (!notification.isRead) {
          await controller.markAsRead(notification.id);
        }
        final opened = openNotificationDestination({
          ...notification.data,
          'notification_type': notification.notificationType,
          if (notification.orderId != null) 'order_id': notification.orderId,
        });
        if (!opened && notification.title.toLowerCase().contains('review') && notification.orderId != null) {
          Get.to(() => LeaveReviewPage(orderId: notification.orderId));
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppStyles.surface,
          borderRadius: BorderRadius.circular(AppStyles.radiusLg),
          boxShadow: notification.isRead ? null : AppStyles.elevation1,
          border: notification.isRead
              ? Border.all(color: AppStyles.hairline)
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppStyles.surfaceSunken,
                borderRadius: BorderRadius.circular(AppStyles.radiusSm),
              ),
              child: Icon(
                _getIconForNotification(notification.title),
                size: 20,
                color: AppStyles.ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppType.titleStrong.copyWith(
                            fontSize: 14,
                            color: notification.isRead
                                ? AppStyles.inkSecondary
                                : AppStyles.ink,
                          ),
                        ),
                      ),
                      Text(notification.getFormattedTime(),
                          style: AppType.meta.copyWith(fontSize: 11)),
                      if (!notification.isRead) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppStyles.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: AppType.label.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 1.45,
                      color: notification.isRead
                          ? AppStyles.inkTertiary
                          : AppStyles.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForNotification(String notificationType) {
    final lowerNotificationType  = notificationType.toLowerCase();
    
    if (lowerNotificationType.contains('shipped')) {
      return Icons.local_shipping_outlined;
    } else if (lowerNotificationType.contains('delivered')) {
      return Icons.check_circle_outline_rounded;
    }else if (lowerNotificationType.contains('placed')) {
      return Icons.shopping_bag_outlined;
    } else if (lowerNotificationType.contains('promotion')) {
      return Icons.local_offer_outlined;
    }else if (lowerNotificationType.contains('announcement')) {
      return Icons.campaign_outlined;
    } else {
      return Icons.notifications_none_rounded;
    }
  }
}