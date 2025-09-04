import 'package:flutter/cupertino.dart';

class NavigationService {
  /// Modal popup için standart ClipRRect wrapper ile gösterir
  static Future<T?> showModalPopup<T>({
    required BuildContext context,
    required Widget child,
    bool useClipRRect = true,
    double borderRadius = 8.0,
    bool safeAreaBottom = false,
  }) {
    Widget wrappedChild = child;
    
    if (useClipRRect) {
      wrappedChild = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: child,
      );
    }

    return showCupertinoModalPopup<T>(
      context: context,
      builder: (context) => SafeArea(
        bottom: safeAreaBottom,
        child: wrappedChild,
      ),
    );
  }

  /// Tam ekran modal popup gösterir (ClipRRect kullanmaz)
  static Future<T?> showFullScreenModal<T>({
    required BuildContext context,
    required Widget child,
    bool safeAreaBottom = false,
  }) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (context) => SafeArea(
        bottom: safeAreaBottom,
        child: child,
      ),
    );
  }

  /// DatePicker veya diğer picker'lar için özel container modal
  static Future<T?> showPickerModal<T>({
    required BuildContext context,
    required Widget child,
    double height = 250,
    EdgeInsets? padding,
    EdgeInsets? margin,
  }) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (context) => Container(
        height: height,
        padding: padding ?? const EdgeInsets.only(top: 6),
        margin: margin ?? EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: child,
        ),
      ),
    );
  }

  /// Alert dialog gösterir
  static Future<T?> showAlert<T>({
    required BuildContext context,
    Widget? title,
    Widget? content,
    required List<CupertinoDialogAction> actions,
  }) {
    return showCupertinoDialog<T>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: title,
        content: content,
        actions: actions,
      ),
    );
  }

  /// Başarı mesajı için basit alert
  static Future<void> showSuccessAlert({
    required BuildContext context,
    required String message,
    String buttonText = 'Tamam',
  }) {
    return showAlert(
      context: context,
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          child: Text(buttonText),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  /// Hata mesajı için basit alert
  static Future<void> showErrorAlert({
    required BuildContext context,
    required String message,
    String title = 'Hata',
    String buttonText = 'Tamam',
  }) {
    return showAlert(
      context: context,
      title: Text(title),
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          child: Text(buttonText),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  /// Onay dialog'u gösterir
  static Future<bool> showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'Evet',
    String cancelText = 'İptal',
    bool isDestructive = false,
  }) async {
    final result = await showAlert<bool>(
      context: context,
      title: Text(title),
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          child: Text(cancelText),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        CupertinoDialogAction(
          isDestructiveAction: isDestructive,
          child: Text(confirmText),
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    return result ?? false;
  }
}
