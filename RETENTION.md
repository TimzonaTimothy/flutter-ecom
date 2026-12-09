# Retention work

The Django backend is a separate Git checkout at `backend/`, cloned from https://github.com/TimzonaTimothy/ecom-api-flutter. Its setup, scheduler, API behavior, and deployment notes are documented in [backend/RETENTION.md](backend/RETENTION.md).

The Flutter app adds Buy Again, shopping-alert preferences, and product/order destinations for retention notifications. Use `--dart-define=API_BASE_URL=...` to connect to a backend running these changes. The hosted backend remains the default.

Run the focused app tests with `flutter test test/retention_test.dart test/my_request_test.dart`.

An isolated local backend database and demo shopper are ready. Start it with `backend/.venv312/bin/python backend/manage.py runserver --settings=ecom.settings_local`, then launch Flutter with `--dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1` for an iOS simulator. See the backend guide for demo login details.

My Orders now uses one active-order request, refreshes details from the API, displays saved variants and prices for every item, and provides individual review actions for delivered products. Receipts use actual order data, including when opened after payment. Run `flutter test test/order_flow_test.dart test/retention_test.dart test/my_request_test.dart` for the focused regressions. Backend review changes are covered by `backend/.venv312/bin/python backend/manage.py test order retention --noinput`.
