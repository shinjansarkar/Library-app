import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../providers/library_provider.dart';
import '../widgets/book_cover.dart';
import '../utils/constants.dart';

class AllBooksScreen extends StatefulWidget {
  final Function(int) navigateToTab;

  const AllBooksScreen({
    super.key,
    required this.navigateToTab,
  });

  @override
  State<AllBooksScreen> createState() => _AllBooksScreenState();
}

class _AllBooksScreenState extends State<AllBooksScreen> {
  final _searchController = TextEditingController();
  final _editFormKey = GlobalKey<FormState>();
  
  // Controllers for editing books
  late TextEditingController _editNameController;
  late TextEditingController _editWriterController;
  late TextEditingController _editStockController;
  late TextEditingController _editCostController;
  late TextEditingController _editSellingController;
  late TextEditingController _editNotesController;
  
  String _editCategory = 'Fiction';
  int _editColorIndex = 0;
  String? _editImagePath;

  @override
  void initState() {
    super.initState();
    _editNameController = TextEditingController();
    _editWriterController = TextEditingController();
    _editStockController = TextEditingController();
    _editCostController = TextEditingController();
    _editSellingController = TextEditingController();
    _editNotesController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _editNameController.dispose();
    _editWriterController.dispose();
    _editStockController.dispose();
    _editCostController.dispose();
    _editSellingController.dispose();
    _editNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final books = provider.books.where((book) {
      final query = _searchController.text.trim().toLowerCase();
      if (query.isEmpty) return true;
      return book.name.toLowerCase().contains(query) ||
          book.writer.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);
    }).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Breakpoints
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 850;
    final isMobile = screenWidth < 600;

    // Mini stats values
    final totalInventory = provider.totalStockCount;
    final lowStockAlerts = provider.lowStockCount;
    final totalWriters = provider.totalWritersCount;

    // Pre-build Mini Stat Cards
    final totalInvStat = _buildMiniStatCard(
      context,
      Icons.inventory_2_outlined,
      'Total Inventory',
      '$totalInventory pcs',
      Colors.teal,
    );

    final lowStockStat = _buildMiniStatCard(
      context,
      Icons.warning_amber_outlined,
      'Low Stock alerts',
      '$lowStockAlerts titles',
      lowStockAlerts > 0 ? AppColors.criticalRed : Colors.green,
    );

    final writersStat = _buildMiniStatCard(
      context,
      Icons.person_outline,
      'Total Authors',
      '$totalWriters authors',
      Colors.indigo,
    );

    // Responsive Filter/Stats Widget
    Widget filterAndStatsWidget;
    if (isSmallScreen) {
      filterAndStatsWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Box (full width)
          _buildSearchBox(isDark),
          const SizedBox(height: 12),
          // Horizontal scrolling mini stats
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                totalInvStat,
                const SizedBox(width: 12),
                lowStockStat,
                const SizedBox(width: 12),
                writersStat,
              ],
            ),
          ),
        ],
      );
    } else {
      filterAndStatsWidget = Row(
        children: [
          // Search Box
          Expanded(
            flex: 3,
            child: _buildSearchBox(isDark),
          ),
          const SizedBox(width: 16),
          // Stats Row
          totalInvStat,
          const SizedBox(width: 12),
          lowStockStat,
          const SizedBox(width: 12),
          writersStat,
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. FILTER / MINI STATS BAR
          filterAndStatsWidget,
          SizedBox(height: isMobile ? 16 : 24),

          // 2. INVENTORY TABLE / LIST VIEW CARD
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
                borderRadius: AppStyles.cardRadius,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
                boxShadow: AppStyles.cardShadow(isDark),
              ),
              clipBehavior: Clip.antiAlias,
              child: books.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.hourglass_empty,
                            color: isDark ? Colors.white30 : Colors.black26,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchController.text.trim().isNotEmpty
                                ? 'No search results found.'
                                : 'Your catalog is completely empty.',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _searchController.text.trim().isNotEmpty
                                ? 'Try clearing or changing your search criteria.'
                                : 'Catalog a new book using the sidebar form.',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : isSmallScreen
                      ? _buildMobileCardList(books, provider, isDark)
                      : _buildDesktopTable(books, provider, isDark),
            ),
          ),
        ],
      ),
    );
  }

  // Mobile list of cards

  Widget _buildMobileCardList(List<Book> books, LibraryProvider provider, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        final isLowStock = book.stock < 15;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          color: isDark ? const Color(0xFF1E2633) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Book Cover
                    BookCoverWidget(
                      book: book,
                      width: 50,
                      height: 70,
                    ),
                    const SizedBox(width: 12),
                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'by ${book.writer}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          // Category badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.primaryBlue.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              book.category,
                              style: const TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Price & Stock
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${book.costPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isLowStock ? AppColors.errorBg : AppColors.successBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$isLowStock' == 'true' ? '${book.stock} Stock (Low)' : '${book.stock} Units',
                            style: TextStyle(
                              color: isLowStock ? AppColors.criticalRed : AppColors.successText,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 20),
                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'ID: ${book.id ?? "N/A"}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _showEditDialog(context, book, provider),
                      icon: const Icon(Icons.edit_outlined),
                      color: AppColors.primaryBlue,
                      iconSize: 18,
                      tooltip: 'Edit details',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _confirmDelete(context, book, provider),
                      icon: const Icon(Icons.delete_outline),
                      color: AppColors.criticalRed,
                      iconSize: 18,
                      tooltip: 'Delete book',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Desktop tabular list

  Widget _buildDesktopTable(List<Book> books, LibraryProvider provider, bool isDark) {
    return Column(
      children: [
        // TABLE HEADER
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2633) : const Color(0xFFF3F4F6),
            border: Border(
              bottom: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
          ),
          child: Row(
            children: [
              _buildHeaderCell('Cover', 1),
              _buildHeaderCell('Book Details', 4),
              _buildHeaderCell('Category', 2),
              _buildHeaderCell('Price', 2),
              _buildHeaderCell('Stock Status', 2),
              _buildHeaderCell('Actions', 2),
            ],
          ),
        ),
        
        // TABLE ITEMS LIST
        Expanded(
          child: ListView.separated(
            itemCount: books.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            itemBuilder: (context, index) {
              final book = books[index];
              final isLowStock = book.stock < 15;

              return InkWell(
                onTap: () => _showEditDialog(context, book, provider),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      // 1. Cover Preview
                      Expanded(
                        flex: 1,
                        child: BookCoverWidget(
                          book: book,
                          width: 40,
                          height: 56,
                        ),
                      ),
                      
                      // 2. Book Title & Writer
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              book.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'by ${book.writer} • ID: ${book.id ?? "N/A"}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // 3. Category Badge
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.primaryBlue.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              book.category,
                              style: const TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 4. Cost Price
                      Expanded(
                        flex: 2,
                        child: Text(
                          '\$${book.costPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // 5. Stock Level & Badge
                      Expanded(
                        flex: 2,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isLowStock ? AppColors.errorBg : AppColors.successBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${book.stock} left',
                                style: TextStyle(
                                  color: isLowStock ? AppColors.criticalRed : AppColors.successText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 6. Action Buttons
                      Expanded(
                        flex: 2,
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => _showEditDialog(context, book, provider),
                              icon: const Icon(Icons.edit_outlined),
                              color: AppColors.primaryBlue,
                              iconSize: 18,
                              tooltip: 'Edit details',
                            ),
                            IconButton(
                              onPressed: () => _confirmDelete(context, book, provider),
                              icon: const Icon(Icons.delete_outline),
                              color: AppColors.criticalRed,
                              iconSize: 18,
                              tooltip: 'Delete book',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --- Sub components ---

  Widget _buildSearchBox(bool isDark) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2633) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {}); // Redraw table results
        },
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search books by title, author name...',
          hintStyle: TextStyle(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            fontSize: 13,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            size: 18,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 32),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 16),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, int flex) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMiniStatCard(BuildContext context, IconData icon, String title, String value, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Actions Confirmation & Dialogs ---

  void _confirmDelete(BuildContext context, Book book, LibraryProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber, color: AppColors.criticalRed),
            SizedBox(width: 8),
            Text('Confirm Deletion'),
          ],
        ),
        content: Text('Are you sure you want to permanently delete "${book.name}" from your catalog? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (book.id != null) {
                await provider.deleteBook(book.id!);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('"${book.name}" deleted from records.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.criticalRed, foregroundColor: Colors.white),
            child: const Text('Delete permanently'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Book book, LibraryProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Initialize edit fields
    _editNameController.text = book.name;
    _editWriterController.text = book.writer;
    _editStockController.text = '${book.stock}';
    _editCostController.text = '${book.costPrice}';
    _editSellingController.text = book.sellingPrice != null ? '${book.sellingPrice}' : '';
    _editNotesController.text = book.description ?? '';
    _editCategory = book.category;
    _editColorIndex = book.coverColorIndex;
    _editImagePath = book.coverImagePath;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
            shape: RoundedRectangleBorder(
              borderRadius: AppStyles.cardRadius,
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            title: Row(
              children: [
                const Icon(Icons.edit_note_outlined, color: AppColors.primaryBlue, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Modify Catalog: ${book.name}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 550,
              child: SingleChildScrollView(
                child: Form(
                  key: _editFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDialogField('Book Title *', _editNameController, (val) => val == null || val.trim().isEmpty ? 'Title required' : null, isDark),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildDialogField('Writer / Author *', _editWriterController, (val) => val == null || val.trim().isEmpty ? 'Author required' : null, isDark),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDialogDropdown(provider, isDark, setDialogState),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildDialogField('Stock Count *', _editStockController, (val) {
                              if (val == null || val.isEmpty) return 'Stock required';
                              final parsed = int.tryParse(val);
                              if (parsed == null || parsed < 0) return 'Non-negative integer';
                              return null;
                            }, isDark, isNumeric: true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDialogField('Cost Price (\$) *', _editCostController, (val) {
                              if (val == null || val.isEmpty) return 'Cost required';
                              final parsed = double.tryParse(val);
                              if (parsed == null || parsed < 0) return 'Valid positive number';
                              return null;
                            }, isDark, isNumeric: true),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildDialogField('Selling Price (\$) (Optional)', _editSellingController, (val) {
                              if (val != null && val.trim().isNotEmpty) {
                                final parsed = double.tryParse(val);
                                if (parsed == null || parsed < 0) return 'Valid positive number';
                              }
                              return null;
                            }, isDark, isNumeric: true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildDialogField('Internal Summary / Notes', _editNotesController, null, isDark, isLongText: true),
                      const SizedBox(height: 16),
                      // Visual cover color adjustment
                      Row(
                        children: [
                          const Text('Gradient Cover Color:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 12),
                          Wrap(
                            spacing: 6,
                            children: List.generate(AppColors.bookGradients.length, (idx) {
                              final isSelected = _editColorIndex == idx && _editImagePath == null;
                              return GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    _editColorIndex = idx;
                                    _editImagePath = null;
                                  });
                                },
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.bookGradients[idx],
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? Colors.white : Colors.transparent,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      if (isSelected) const BoxShadow(color: AppColors.primaryBlue, blurRadius: 4)
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel Edit'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (_editFormKey.currentState!.validate()) {
                    final updatedBook = Book(
                      id: book.id,
                      name: _editNameController.text.trim(),
                      writer: _editWriterController.text.trim(),
                      category: _editCategory,
                      stock: int.parse(_editStockController.text.trim()),
                      costPrice: double.parse(_editCostController.text.trim()),
                      sellingPrice: _editSellingController.text.trim().isNotEmpty
                          ? double.parse(_editSellingController.text.trim())
                          : null,
                      dateAdded: book.dateAdded, // Preserve original date
                      description: _editNotesController.text.trim(),
                      coverColorIndex: _editColorIndex,
                      coverImagePath: _editImagePath,
                    );

                    await provider.updateBook(updatedBook);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Changes cataloged successfully.'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white),
                child: const Text('Save Details'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDialogField(String label, TextEditingController ctrl, String? Function(String?)? validator, bool isDark, {bool isNumeric = false, bool isLongText = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2633) : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: TextFormField(
            controller: ctrl,
            validator: validator,
            maxLines: isLongText ? 3 : 1,
            keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDialogDropdown(LibraryProvider provider, bool isDark, StateSetter setDialogState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2633) : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _editCategory,
              dropdownColor: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
              isExpanded: true,
              style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 13),
              onChanged: (val) {
                if (val != null) {
                  setDialogState(() {
                    _editCategory = val;
                  });
                }
              },
              items: provider.categories
                  .where((cat) => cat != 'All Genres')
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}
