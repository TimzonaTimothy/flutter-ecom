import 'dart:async';
import 'package:heroine/heroine.dart';
import 'package:ecom_app/cart/controllers/cart_controller.dart';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth/service/auth_service.dart';
import 'base/widgets/primary_input.dart';
import 'base/res/styles/app_styles.dart';
import 'cart/views/cart_screen.dart';
import 'cart/views/checkout_screen.dart';
import 'order/views/my_orders_screen.dart';
import 'order/views/payment_methods_screen.dart';
import 'order/views/track_order_screen.dart';
import 'products/views/product_detail.dart';
import 'splashscreen/splash_screen.dart';
import 'firebase_options.dart';

const _receiptOnly = bool.fromEnvironment('DEMO_RECEIPT_ONLY');
const _assets = 'http://127.0.0.1:18762';
const _date = '2026-11-24T12:00:00Z';
const _category = {
  'id': 1,
  'title': 'Outerwear',
  'slug': 'outerwear',
  'image': '$_assets/jacket.png'
};
const _brand = {'id': 1, 'title': 'Studio'};
const _product = {
  'id': 1,
  'category': _category,
  'brand': _brand,
  'title': 'Tailored Olive Blazer',
  'slug': 'tailored-olive-blazer',
  'description':
      'A tailored olive blazer with a clean silhouette and a classic two-button front.',
  'stock': 12,
  'is_featured': true,
  'is_available': true,
  'original_price': '72.00',
  'discount_price': null,
  'rating': 4.8,
  'product_type': 'Men',
  'sizes': ['S', 'M', 'L'],
  'colors': ['Olive'],
  'imageUrls': ['$_assets/jacket.png'],
  'created_date': _date,
  'modified_date': _date,
};
const _address = {
  'id': 1,
  'address': '24 Market Street, Demo City',
  'phone': '555-0100',
  'addressType': 'home',
  'isDefault': true,
  'lat': 0.0,
  'lng': 0.0,
};
const _prices = {
  'subtotal': '72.00',
  'shipping': '5.00',
  'tax': '2.50',
  'total': '79.50'
};
const _checkout = {
  'id': 1042,
  ..._prices,
  'payment_status': 'Unpaid',
  'delivery_status': 'Pending'
};

final _caption = ValueNotifier('Open Zona Shop');
bool _hasCartItem = false;
bool _paid = false;
bool _shipped = false;
int _pointer = 700;
Element? _shell;

class _DemoImageClient implements HttpClient {
  _DemoImageClient(this._client);

  final HttpClient _client;

  @override
  set autoUncompress(bool value) => _client.autoUncompress = value;

  @override
  Future<HttpClientRequest> getUrl(Uri url) => _client.getUrl(
        url.host == 'img.freepik.com' ? Uri.parse('$_assets/e.jpg') : url,
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DemoAuth extends AuthService {
  @override
  Future<String?> getToken() async => 'local-demo';

  @override
  Future<void> checkAuthenticationStatus() async {}

  @override
  Future<void> handleSuccessfulLogin(String accessToken, String refreshToken,
      {bool rememberMe = false}) async {}
}

http.Response _respond(Object value, [int code = 200]) =>
    http.Response(jsonEncode(value), code,
        headers: {'content-type': 'application/json'});

Map<String, dynamic> _order() => {
      ..._checkout,
      'created_date': _date,
      'address': _address,
      'payment_status': _paid ? 'Paid' : 'Unpaid',
      'payment_mode': _paid ? 'Stripe' : null,
      'delivery_status': _shipped ? 'Shipped' : 'Pending',
      'total_quantity': 1,
      'rated': [],
      'order_products': [
        {
          'product_id': 1,
          'title': 'Tailored Olive Blazer',
          'price': '72.00',
          'quantity': 1,
          'color': 'Olive',
          'size': 'M',
          'imageUrl': '$_assets/jacket.png',
        }
      ],
    };

Future<http.Response> _mockApi(http.Request request) async {
  final path = request.url.path;
  if (path.endsWith('/auth/login/')) {
    return _respond({
      'access': 'demo',
      'refresh': 'demo',
      'user': {'id': 101}
    });
  }
  if (path.endsWith('/products/categories/')) return _respond([_category]);
  if (path.endsWith('/products/1/')) return _respond(_product);
  if (path.endsWith('/products/') || path.endsWith('/products/feed/'))
    return _respond({
      'next': null,
      'results': [_product]
    });
  if (path.endsWith('/address/addresslist/')) return _respond([_address]);
  if (path.endsWith('/cart/add/')) {
    _hasCartItem = true;
    return _respond({'message': 'Added'}, 201);
  }
  if (path.endsWith('/cart/me/')) {
    return _respond(_hasCartItem
        ? [
            {
              'id': 1,
              'product': _product,
              'quantity': 1,
              'size': 'M',
              'color': 'Olive'
            }
          ]
        : []);
  }
  if (path.endsWith('/orders/quote/')) return _respond(_prices);
  if (path.endsWith('/orders/add/')) return _respond(_checkout, 201);
  if (path.contains('/initiate-stripe-payment/')) {
    return _respond({
      'reused': true,
      'data': {
        'link': 'https://checkout.stripe.com/demo',
        'reference': 'demo-payment'
      },
    }, 201);
  }
  if (path.contains('/verify-stripe-payment/')) {
    _paid = true;
    _hasCartItem = false;
    return _respond({'payment_status': 'Paid'});
  }
  if (path.endsWith('/orders/single/1042/')) return _respond(_order());
  if (path.endsWith('/orders/me/')) {
    return _respond(request.url.queryParameters['status'] == 'Pending' && _paid
        ? [_order()]
        : []);
  }
  if (path.contains('notifications'))
    return path.endsWith('/count/')
        ? _respond({'unread_count': 0})
        : _respond([]);
  return _respond([]);
}

Future<void> _delay(int milliseconds) =>
    Future<void>.delayed(Duration(milliseconds: milliseconds));

Element? _findLabel(String label) {
  Element? found;
  void visit(Element element) {
    if (found != null) return;
    final widget = element.widget;
    if (widget is Offstage && widget.offstage) return;
    if (widget is Text &&
        widget.data == label &&
        ModalRoute.of(element)?.isCurrent != false &&
        element.renderObject is RenderBox) {
      found = element;
      return;
    }
    element.visitChildren(visit);
  }

  if (_shell case final root?) root.visitChildren(visit);
  return found;
}

Future<bool> _tap(String label) async {
  final target = _findLabel(label);
  if (target == null) {
    debugPrint('WALKTHROUGH: missing $label');
    return false;
  }
  await Scrollable.ensureVisible(target,
      alignment: .65, duration: const Duration(milliseconds: 300));
  await _delay(140);
  final box = target.renderObject! as RenderBox;
  final position = box.localToGlobal(box.size.center(Offset.zero));
  final pointer = _pointer++;
  GestureBinding.instance.handlePointerEvent(
      PointerDownEvent(pointer: pointer, position: position));
  await _delay(70);
  GestureBinding.instance
      .handlePointerEvent(PointerUpEvent(pointer: pointer, position: position));
  debugPrint('WALKTHROUGH: tapped $label');
  return true;
}

void _fillField(String hint, String value) {
  void visit(Element element) {
    if (element.widget is Offstage && (element.widget as Offstage).offstage)
      return;
    final widget = element.widget;
    if (widget is PrimaryInput &&
        widget.hintText == hint &&
        ModalRoute.of(element)?.isCurrent != false) {
      widget.controller.text = value;
      return;
    }
    element.visitChildren(visit);
  }

  _shell?.visitChildren(visit);
}

Future<void> _walkthrough() async {
  await _delay(3400);
  _caption.value = 'Sign in with a demo account';
  await _delay(800);
  await _tap('Sign In');
  await _delay(1450);
  _fillField('Email', 'shopper@example.com');
  await _delay(650);
  _fillField('Password', 'demo-password');
  await _delay(1400);
  await _tap('Sign In');
  await _delay(1000);

  _caption.value = 'Browse the catalog';
  await _delay(4700);

  _caption.value = 'Choose a size and color';
  unawaited(Get.to(() => const ProductDetail(productId: 1)));
  await _delay(3800);
  await _tap('M');
  await _tap('Olive');
  await _delay(1100);
  await _tap('Add to Cart');
  await _delay(2650);

  _caption.value = 'Review your cart';
  unawaited(Get.to(() => const CartScreen()));
  await _delay(5200);

  _caption.value = 'Confirm the delivery address';
  if (!await _tap('Proceed to checkout')) {
    unawaited(Get.to(() => const CheckoutPage()));
  }
  await _delay(4300);

  _caption.value = 'Review the total and choose a payment method';
  if (!await _tap('Continue')) {
    unawaited(Get.to(() => const PaymentMethodsScreen()));
  }
  await _delay(1800);
  await _tap('Stripe');
  await _delay(3600);

  _caption.value = 'Simulated payment confirmation';
  await _tap('Pay Now');
  await _delay(5900);
  debugPrint('WALKTHROUGH: simulated payment $_paid');

  _shipped = true;
  _caption.value = 'Find the purchase in My Orders';
  unawaited(Get.to(() => const OrdersScreen()));
  await _delay(4300);

  _caption.value = 'Track delivery and view the receipt';
  if (!await _tap('Track Order')) {
    unawaited(Get.to(() => const TrackOrderPage(orderId: 1042)));
  }
  await _delay(5500);
  _caption.value = 'View the saved receipt';
  await _tap('View Receipt');
  await _delay(700);
  if (_findLabel('Receipt #1042') == null) {
    unawaited(
        Get.to(() => const TrackOrderPage(orderId: 1042, isReceipt: true)));
  }
  await _delay(4200);
  _caption.value = 'Order #1042 · Shipped';
  await File('${Directory.systemTemp.path}/ecom-demo-complete')
      .writeAsString(_paid ? 'paid' : 'unpaid');
}

void main() {
  final nativeClient = HttpClient();
  HttpOverrides.runZoned(
    () => http.runWithClient(() async {
      WidgetsFlutterBinding.ensureInitialized();
      try {
        await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform);
      } catch (error) {
        await File('${Directory.systemTemp.path}/ecom-demo-start-error')
            .writeAsString(error.toString());
        rethrow;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.setBool('has_seen_onboarding', true);
      Get.put<AuthService>(_DemoAuth(), permanent: true);
      Get.put(CartController(), permanent: true);
      if (_receiptOnly) {
        _paid = true;
        _shipped = true;
        _caption.value = 'View the saved receipt';
      }
      runApp(GetMaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorObservers: [HeroineController()],
        theme: ThemeData(
          textTheme: GoogleFonts.poppinsTextTheme(),
          colorScheme: ColorScheme.fromSeed(seedColor: AppStyles.bgColor),
          useMaterial3: true,
        ),
        home: _receiptOnly
            ? const TrackOrderPage(orderId: 1042, isReceipt: true)
            : const SplashScreen(),
        builder: (context, child) {
          _shell = context as Element;
          return Material(
            color: const Color(0xff1e1b18),
            child: Column(
              children: [
                Expanded(child: child!),
                ColoredBox(
                  color: const Color(0xff1e1b18),
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: ValueListenableBuilder<String>(
                        valueListenable: _caption,
                        builder: (_, caption, __) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('ZONA SHOP  /  DEMO DATA',
                                style: TextStyle(
                                  color: Color(0xffffa34a),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.3,
                                )),
                            const SizedBox(height: 3),
                            Text(caption,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ));
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!_receiptOnly) {
          unawaited(_walkthrough());
          return;
        }
        await _delay(6200);
        await File('${Directory.systemTemp.path}/ecom-demo-complete')
            .writeAsString('paid');
      });
    }, () => MockClient(_mockApi)),
    createHttpClient: (context) => _DemoImageClient(nativeClient),
  );
}
