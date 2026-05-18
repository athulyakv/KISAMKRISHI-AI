import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HistoryItem {
  final String titleKey;
  final String subtitle;
  final IconData icon;
  final DateTime timestamp;

  HistoryItem({
    required this.titleKey,
    required this.subtitle,
    required this.icon,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'titleKey': titleKey,
    'subtitle': subtitle,
    'iconCode': icon.codePoint,
    'timestamp': timestamp.toIso8601String(),
  };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
    titleKey: json['titleKey'],
    subtitle: json['subtitle'],
    icon: IconData(json['iconCode'], fontFamily: 'MaterialIcons'),
    timestamp: DateTime.parse(json['timestamp']),
  );
}

class HistoryNotifier extends StateNotifier<List<HistoryItem>> {
  HistoryNotifier() : super([]) {
    _loadHistory();
  }

  static const _boxName = 'history_box';

  Future<void> _loadHistory() async {
    final box = await Hive.openBox(_boxName);
    final List<dynamic> raw = box.get('items', defaultValue: []);
    state = raw.map((e) {
      final Map<dynamic, dynamic> map = e as Map;
      return HistoryItem.fromJson(map.cast<String, dynamic>());
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> addItem({
    required String titleKey,
    required String subtitle,
    required IconData icon,
  }) async {
    final newItem = HistoryItem(
      titleKey: titleKey,
      subtitle: subtitle,
      icon: icon,
      timestamp: DateTime.now(),
    );

    final box = await Hive.openBox(_boxName);
    final List<HistoryItem> newList = [newItem, ...state];
    // Keep only last 10 items
    if (newList.length > 10) newList.removeRange(10, newList.length);
    
    state = newList;
    await box.put('items', state.map((e) => e.toJson()).toList());
  }
}

final historyProvider = StateNotifierProvider<HistoryNotifier, List<HistoryItem>>((ref) {
  return HistoryNotifier();
});
