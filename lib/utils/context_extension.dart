
import 'package:flutter/widgets.dart';

extension ContextExtension on BuildContext {
  EdgeInsets get insets => MediaQuery.of(this).viewInsets;
}