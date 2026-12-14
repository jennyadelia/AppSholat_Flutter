import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Model untuk menampung data bookmark
class BookmarkModel {
  final int surahId;
  final String surahName;
  final int ayahNumber;

  BookmarkModel({
    required this.surahId,
    required this.surahName,
    required this.ayahNumber,
  });

  // Mengubah objek ke format JSON (String)
  Map<String, dynamic> toJson() => {
    'surahId': surahId,
    'surahName': surahName,
    'ayahNumber': ayahNumber,
  };

  // Mengubah dari JSON (String) ke objek
  factory BookmarkModel.fromJson(Map<String, dynamic> json) => BookmarkModel(
    surahId: json['surahId'],
    surahName: json['surahName'],
    ayahNumber: json['ayahNumber'],
  );
}

// Service untuk mengelola data di SharedPreferences
class BookmarkService {
  static const String _key = 'user_bookmarks';

  // 1. Ambil semua bookmark
  static Future<List<BookmarkModel>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? bookmarksString = prefs.getString(_key);

    if (bookmarksString == null) return [];

    final List<dynamic> jsonList = jsonDecode(bookmarksString);
    return jsonList.map((json) => BookmarkModel.fromJson(json)).toList();
  }

  // 2. Simpan bookmark baru
  static Future<void> addBookmark(BookmarkModel bookmark) async {
    final prefs = await SharedPreferences.getInstance();
    final List<BookmarkModel> currentBookmarks = await getBookmarks();

    // Cek agar tidak ada duplikat (surah & ayat yang sama)
    bool isExist = currentBookmarks.any(
      (b) =>
          b.surahId == bookmark.surahId && b.ayahNumber == bookmark.ayahNumber,
    );

    if (!isExist) {
      currentBookmarks.add(bookmark);
      final String jsonString = jsonEncode(
        currentBookmarks.map((b) => b.toJson()).toList(),
      );
      await prefs.setString(_key, jsonString);
    }
  }

  // 3. Hapus bookmark
  static Future<void> removeBookmark(int surahId, int ayahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final List<BookmarkModel> currentBookmarks = await getBookmarks();

    currentBookmarks.removeWhere(
      (b) => b.surahId == surahId && b.ayahNumber == ayahNumber,
    );

    final String jsonString = jsonEncode(
      currentBookmarks.map((b) => b.toJson()).toList(),
    );
    await prefs.setString(_key, jsonString);
  }
}
