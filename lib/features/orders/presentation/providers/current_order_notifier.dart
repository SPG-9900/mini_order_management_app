import 'package:flutter_riverpod/flutter_riverpod.dart';

class CurrentOrderNotifier extends StateNotifier<Map<String, dynamic>> {
  CurrentOrderNotifier()
    : super({
        'selectedItems': <Map<String, dynamic>>[],
        'selectedTable': 'T1 (Table)',
      });

  void addItem(Map<String, dynamic> item) {
    final List<Map<String, dynamic>> updatedItems =
        List<Map<String, dynamic>>.from(state['selectedItems']);
    final int existingIndex = updatedItems.indexWhere(
      (element) => element['name'] == item['name'],
    );

    if (existingIndex != -1) {
      updatedItems[existingIndex]['qty']++;
    } else {
      updatedItems.add({...item, 'qty': 1});
    }
    state = {...state, 'selectedItems': updatedItems};
  }

  void removeItem(Map<String, dynamic> item) {
    final List<Map<String, dynamic>> updatedItems =
        List<Map<String, dynamic>>.from(state['selectedItems']);
    final int existingIndex = updatedItems.indexWhere(
      (element) => element['name'] == item['name'],
    );

    if (existingIndex != -1) {
      updatedItems.removeAt(existingIndex);
    }
    state = {...state, 'selectedItems': updatedItems};
  }

  void setSelectedTable(String table) {
    state = {...state, 'selectedTable': table};
  }

  void clearSelectedItems() {
    state = {...state, 'selectedItems': <Map<String, dynamic>>[]};
  }
}

final currentOrderProvider =
    StateNotifierProvider<CurrentOrderNotifier, Map<String, dynamic>>(
      (ref) => CurrentOrderNotifier(),
    );
