import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/book.dart';
import '../database/database_helper.dart';

class LibraryProvider with ChangeNotifier {
  List<Book> _books = [];
  List<Book> _filteredBooks = [];
  bool _isLoading = false;
  
  // Search & Filter state
  String _searchQuery = '';
  String _selectedCategory = 'All Genres';
  bool _showLowStockOnly = false;
  
  // Theme state
  ThemeMode _themeMode = ThemeMode.light; // Default to a white/light theme
  
  // Profile settings
  String _adminName = 'Alex Sterling';
  String _adminRole = 'Senior Librarian';
  String? _adminAvatarPath;

  // Getters
  List<Book> get books => _books;
  List<Book> get filteredBooks => _filteredBooks;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get showLowStockOnly => _showLowStockOnly;
  ThemeMode get themeMode => _themeMode;
  String get adminName => _adminName;
  String get adminRole => _adminRole;
  String? get adminAvatarPath => _adminAvatarPath;

  // Custom Categories list
  final List<String> categories = [
    'All Genres',
    'Fiction',
    'Self-Help',
    'Sci-Fi',
    'Technology',
    'Finance',
    'Thriller',
    'Psychology',
    'Business',
    'History',
    'Biography',
  ];

  // Dashboard Stats
  int get totalBooksCount => _books.length;
  
  int get totalStockCount {
    return _books.fold(0, (sum, book) => sum + book.stock);
  }
  
  int get totalWritersCount {
    return _books.map((book) => book.writer.trim().toLowerCase()).toSet().length;
  }
  
  int get lowStockCount {
    return _books.where((book) => book.stock < 5).length;
  }

  List<Book> get lowStockBooks {
    return _books.where((book) => book.stock < 5).toList();
  }

  List<Book> get recentlyAddedBooks {
    final sorted = List<Book>.from(_books);
    sorted.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    return sorted.take(5).toList();
  }

  // Map category distributions for charts
  Map<String, double> get categoryDistribution {
    if (_books.isEmpty) return {};
    final Map<String, int> counts = {};
    for (var book in _books) {
      counts[book.category] = (counts[book.category] ?? 0) + 1;
    }
    
    final Map<String, double> distribution = {};
    final total = _books.length;
    counts.forEach((cat, count) {
      distribution[cat] = (count / total) * 100;
    });
    return distribution;
  }

  // Load books from database
  Future<void> fetchBooks() async {
    _isLoading = true;
    notifyListeners();
    try {
      _books = await DatabaseHelper.instance.getAllBooks();
      _applyFilters();
    } catch (e) {
      debugPrint("Error fetching books: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a book
  Future<bool> addBook(Book book) async {
    try {
      await DatabaseHelper.instance.insertBook(book);
      await fetchBooks();
      return true;
    } catch (e) {
      debugPrint("Error adding book: $e");
      return false;
    }
  }

  // Update a book
  Future<bool> updateBook(Book book) async {
    try {
      await DatabaseHelper.instance.updateBook(book);
      await fetchBooks();
      return true;
    } catch (e) {
      debugPrint("Error updating book: $e");
      return false;
    }
  }

  // Delete a book
  Future<bool> deleteBook(int id) async {
    try {
      await DatabaseHelper.instance.deleteBook(id);
      await fetchBooks();
      return true;
    } catch (e) {
      debugPrint("Error deleting book: $e");
      return false;
    }
  }

  // Toggle Theme
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  // Update admin profile
  void updateAdminProfile(String name, String role, String? avatarPath) {
    _adminName = name;
    _adminRole = role;
    _adminAvatarPath = avatarPath;
    notifyListeners();
  }

  // Set Search Query
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  // Set Category Filter
  void setSelectedCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  // Toggle Low Stock Filter
  void toggleLowStockOnly(bool value) {
    _showLowStockOnly = value;
    _applyFilters();
  }

  // Reset Filters
  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'All Genres';
    _showLowStockOnly = false;
    _applyFilters();
  }

  // Apply filters in memory for instant fast searching
  void _applyFilters() {
    _filteredBooks = _books.where((book) {
      final matchesSearch = book.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.writer.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.category.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesCategory = _selectedCategory == 'All Genres' || book.category == _selectedCategory;
      final matchesLowStock = !_showLowStockOnly || book.stock < 5;
      
      return matchesSearch && matchesCategory && matchesLowStock;
    }).toList();
    notifyListeners();
  }

  // Export DB Backup
  Future<String?> exportBackup() async {
    try {
      final selectedDirectory = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Select Backup Destination Folder',
      );
      if (selectedDirectory != null) {
        return await DatabaseHelper.instance.exportDatabase(selectedDirectory);
      }
    } catch (e) {
      debugPrint("Error exporting backup: $e");
    }
    return null;
  }

  // Import DB Backup
  Future<bool> importBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Select Database Backup File (.db)',
        type: FileType.any,
      );
      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        if (path.endsWith('.db') || path.contains('LibManagerPro_Backup')) {
          await DatabaseHelper.instance.importDatabase(path);
          await fetchBooks();
          return true;
        }
      }
    } catch (e) {
      debugPrint("Error importing backup: $e");
    }
    return false;
  }
}
