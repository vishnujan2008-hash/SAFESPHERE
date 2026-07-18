import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookmarkService {
  static final BookmarkService _instance = BookmarkService._internal();
  factory BookmarkService() => _instance;
  BookmarkService._internal();

  static const String _key = 'safesphere_bookmarks';
  final ValueNotifier<List<String>> bookmarkedIds = ValueNotifier<List<String>>([]);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    bookmarkedIds.value = prefs.getStringList(_key) ?? [];
  }

  Future<void> toggleBookmark(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<String>.from(bookmarkedIds.value);
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.add(id);
    }
    await prefs.setStringList(_key, current);
    bookmarkedIds.value = current;
  }

  bool isBookmarked(String id) {
    return bookmarkedIds.value.contains(id);
  }
}
