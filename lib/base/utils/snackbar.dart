import '../widgets/app_toast.dart';

// App-wide messages. These show a minimal glass toast (see AppToast); the
// names are kept from the old Get.snackbar helpers so call sites don't change.
// No default "Success"/"Error" title: the icon already says that.

void showSuccessSnackbar(String text, {String? title}) =>
    AppToast.show(text, title: title, type: ToastType.success);

void showFailureSnackbar(String text, {String? title}) =>
    AppToast.show(text, title: title, type: ToastType.error);

void showInfoSnackbar(String text, {String? title}) =>
    AppToast.show(text, title: title, type: ToastType.info);
