import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../models/book.dart';
import '../widgets/book_cover.dart';
import '../utils/constants.dart';

class SearchScreen extends StatefulWidget {
  final Function(int) navigateToTab;

  const SearchScreen({
    super.key,
    required this.navigateToTab,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Synchronize initial query from provider if any exists
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<LibraryProvider>(context, listen: false);
      _searchController.text = provider.searchQuery;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filteredBooks = provider.filteredBooks;

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 650;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // SEARCH & CONTROLS BOX
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
                  borderRadius: AppStyles.cardRadius,
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                  boxShadow: AppStyles.cardShadow(isDark),
                ),
                child: Column(
                  children: [
                    // Search Textfield row
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2633) : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _focusNode,
                              onChanged: (val) {
                                provider.setSearchQuery(val);
                              },
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                                fontSize: 15,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search by Book Name, Writer, or Category...',
                                hintStyle: TextStyle(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          // Premium keyboard shortcut indicator
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black.withOpacity(0.3) : Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isDark ? Colors.white10 : Colors.black.withOpacity(0.08),
                              ),
                            ),
                            child: Text(
                              'CTRL + K',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quick Category Chips & Stock Toggle Row
                    // Quick Category Chips & Stock Toggle Controls (Responsive)
                    isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'GENRES:',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: provider.categories.take(6).map((category) {
                                          final isSelected = provider.selectedCategory == category;
                                          return Padding(
                                            padding: const EdgeInsets.only(right: 8.0),
                                            child: ChoiceChip(
                                              label: Text(category),
                                              selected: isSelected,
                                              onSelected: (selected) {
                                                if (selected) {
                                                  provider.setSelectedCategory(category);
                                                }
                                              },
                                              selectedColor: AppColors.primaryBlue,
                                              labelStyle: TextStyle(
                                                color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                                                fontSize: 12,
                                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Low Stock Only',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: provider.showLowStockOnly ? AppColors.criticalRed : (isDark ? Colors.white70 : Colors.black87),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Switch(
                                          value: provider.showLowStockOnly,
                                          activeColor: AppColors.criticalRed,
                                          onChanged: (val) {
                                            provider.toggleLowStockOnly(val);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.refresh, size: 20),
                                    tooltip: 'Reset Filters',
                                    onPressed: () {
                                      _searchController.clear();
                                      provider.resetFilters();
                                    },
                                  ),
                                ],
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              const Text(
                                'CATEGORIES:',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Scrollable chip category list
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: provider.categories.take(6).map((category) {
                                      final isSelected = provider.selectedCategory == category;
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 8.0),
                                        child: ChoiceChip(
                                          label: Text(category),
                                          selected: isSelected,
                                          onSelected: (selected) {
                                            if (selected) {
                                              provider.setSelectedCategory(category);
                                            }
                                          },
                                          selectedColor: AppColors.primaryBlue,
                                          labelStyle: TextStyle(
                                            color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                                            fontSize: 12,
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Low Stock Toggle
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      'Low Stock Only',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: provider.showLowStockOnly ? AppColors.criticalRed : (isDark ? Colors.white70 : Colors.black87),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Switch(
                                      value: provider.showLowStockOnly,
                                      activeColor: AppColors.criticalRed,
                                      onChanged: (val) {
                                        provider.toggleLowStockOnly(val);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Reset button
                              IconButton(
                                icon: const Icon(Icons.refresh, size: 20),
                                tooltip: 'Reset Filters',
                                onPressed: () {
                                  _searchController.clear();
                                  provider.resetFilters();
                                },
                              ),
                            ],
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // RESULTS GRID
              Expanded(
                child: filteredBooks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 48, color: isDark ? Colors.white24 : Colors.black26),
                            const SizedBox(height: 12),
                            const Text(
                              'No matching books found.',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            const Text('Try adjusting your search terms or genre filter.'),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisExtent: 310,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: filteredBooks.length,
                        itemBuilder: (context, index) {
                          final book = filteredBooks[index];
                          return _buildBookCard(context, book, isDark);
                        },
                      ),
              ),
            ],
          ),

          // Floating Action Button at bottom-right
          Positioned(
            bottom: 12,
            right: 12,
            child: FloatingActionButton(
              onPressed: () => widget.navigateToTab(2), // Add book screen
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              elevation: 4,
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }

  // Visual Book Card Builder
  Widget _buildBookCard(BuildContext context, Book book, bool isDark) {
    final provider = Provider.of<LibraryProvider>(context, listen: false);

    // Stock Badge details
    Color stockBadgeBg = AppColors.successBg.withOpacity(0.4);
    Color stockBadgeText = AppColors.successText;
    String stockStatus = '${book.stock} Units';
    IconData stockIcon = Icons.check_circle_outline;

    if (book.stock < 5) {
      stockBadgeBg = AppColors.criticalRedBg;
      stockBadgeText = AppColors.criticalRedText;
      stockStatus = '${book.stock} Units • Critical';
      stockIcon = Icons.error_outline;
    } else if (book.stock < 12) {
      stockBadgeBg = AppColors.warningBg;
      stockBadgeText = AppColors.warningText;
      stockStatus = '${book.stock} Units • Low';
      stockIcon = Icons.warning_amber;
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: AppStyles.cardRadius,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: AppStyles.cardShadow(isDark),
      ),
      child: ClipRRect(
        borderRadius: AppStyles.cardRadius,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Cover Graphic Section
                Expanded(
                  child: BookCoverWidget(
                    book: book,
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: 0.0,
                  ),
                ),
                
                // 2. Information Text Section
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.name,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        book.writer,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // Stock status badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: stockBadgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(stockIcon, color: stockBadgeText, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              stockStatus,
                              style: TextStyle(
                                color: stockBadgeText,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Top Category Chip
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  book.category,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Quick Edit floating button on hover
            Positioned(
              bottom: 80,
              right: 12,
              child: FloatingActionButton.small(
                heroTag: 'edit_card_btn_${book.id}',
                onPressed: () => _showEditBookDialog(context, book),
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                child: const Icon(Icons.edit, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reuse the Edit dialog from AllBooksScreen for high consistency!
  void _showEditBookDialog(BuildContext context, Book book) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = Provider.of<LibraryProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: book.name);
    final writerCtrl = TextEditingController(text: book.writer);
    final stockCtrl = TextEditingController(text: book.stock.toString());
    final costCtrl = TextEditingController(text: book.costPrice.toString());
    final sellingCtrl = TextEditingController(text: book.sellingPrice?.toString() ?? '');
    final notesCtrl = TextEditingController(text: book.description ?? '');
    
    String selectedCat = book.category;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
              shape: RoundedRectangleBorder(borderRadius: AppStyles.cardRadius),
              child: Container(
                width: 600,
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Edit Book Specifications',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                _buildEditField('Book Name *', nameCtrl, (val) => val == null || val.isEmpty ? 'Title required' : null),
                                const SizedBox(height: 12),
                                _buildEditField('Writer Name *', writerCtrl, (val) => val == null || val.isEmpty ? 'Writer required' : null),
                                const SizedBox(height: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Category/Genre *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 6),
                                    Container(
                                      height: 38,
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF1E2633) : Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: selectedCat,
                                          dropdownColor: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
                                          isExpanded: true,
                                          style: TextStyle(
                                            color: isDark ? Colors.white : Colors.black,
                                            fontSize: 13,
                                          ),
                                          onChanged: (val) {
                                            if (val != null) {
                                              setDialogState(() {
                                                selectedCat = val;
                                              });
                                            }
                                          },
                                          items: provider.categories
                                              .where((cat) => cat != 'All Genres')
                                              .map((cat) => DropdownMenuItem(
                                                    value: cat,
                                                    child: Text(cat),
                                                  ))
                                              .toList(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              children: [
                                _buildEditField(
                                  'Current Stock *', 
                                  stockCtrl, 
                                  (val) {
                                    if (val == null || val.isEmpty) return 'Stock required';
                                    final stock = int.tryParse(val);
                                    if (stock == null || stock < 0) return 'Invalid stock';
                                    return null;
                                  },
                                  isNumeric: true,
                                ),
                                const SizedBox(height: 12),
                                _buildEditField(
                                  'Cost Price (\$)*', 
                                  costCtrl, 
                                  (val) {
                                    if (val == null || val.isEmpty) return 'Cost required';
                                    final cost = double.tryParse(val);
                                    if (cost == null || cost < 0) return 'Invalid cost';
                                    return null;
                                  },
                                  isNumeric: true,
                                ),
                                const SizedBox(height: 12),
                                _buildEditField(
                                  'Selling Price (\$)', 
                                  sellingCtrl, 
                                  (val) {
                                    if (val != null && val.isNotEmpty) {
                                      final sell = double.tryParse(val);
                                      if (sell == null || sell < 0) return 'Invalid price';
                                    }
                                    return null;
                                  },
                                  isNumeric: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildEditField('Internal Notes', notesCtrl, null, isLongText: true),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () async {
                              if (formKey.currentState!.validate()) {
                                final updated = book.copyWith(
                                  name: nameCtrl.text.trim(),
                                  writer: writerCtrl.text.trim(),
                                  category: selectedCat,
                                  stock: int.parse(stockCtrl.text.trim()),
                                  costPrice: double.parse(costCtrl.text.trim()),
                                  sellingPrice: sellingCtrl.text.trim().isNotEmpty
                                      ? double.parse(sellingCtrl.text.trim())
                                      : null,
                                  description: notesCtrl.text.trim(),
                                );
                                
                                Navigator.pop(context);
                                
                                final success = await provider.updateBook(updated);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(success ? 'Book specifications updated.' : 'Failed to update book.'),
                                      backgroundColor: success ? Colors.green : AppColors.criticalRed,
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.save, size: 16),
                            label: const Text('Save Changes'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEditField(
    String label, 
    TextEditingController ctrl, 
    String? Function(String?)? validator, {
    bool isNumeric = false, 
    bool isLongText = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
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
            maxLines: isLongText ? 2 : 1,
            keyboardType: isNumeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ],
    );
  }
}
