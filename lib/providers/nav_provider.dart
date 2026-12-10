import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tab ដែលកំពុងបើកក្នុង bottom navbar (0 = ទំព័រដើម, 1 = កុំព្យូទ័រ, ...)
class NavIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void set(int index) => state = index;
}

final navIndexProvider =
    NotifierProvider<NavIndexNotifier, int>(NavIndexNotifier.new);
