import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/library_provider.dart';
import '../models/book.dart';
import '../utils/constants.dart';

class AddBookScreen extends StatefulWidget {
  final Function(int) navigateToTab;

  const AddBookScreen({
    super.key,
    required this.navigateToTab,
  });

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _writerController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _costController = TextEditingController(text: '0.00');
  final _sellingController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedCategory = 'Fiction';
  int _selectedColorIndex = 0;
  String? _selectedImagePath;

  @override
  void dispose() {
    _nameController.dispose();
    _writerController.dispose();
    _stockController.dispose();
    _costController.dispose();
    _sellingController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _writerController.clear();
    _stockController.text = '0';
    _costController.text = '0.00';
    _sellingController.clear();
    _notesController.clear();
    setState(() {
      _selectedCategory = 'Fiction';
      _selectedColorIndex = 0;
      _selectedImagePath = null;
    });
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        dialogTitle: 'Select Book Cover Image',
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedImagePath = result.files.single.path;
        });
      }
    } catch (e) {
      debugPrint("Error picking book cover image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Find last added book for bottom tip card
    final recentBooks = provider.recentlyAddedBooks;
    final lastAddedText = recentBooks.isNotEmpty
        ? '"${recentBooks.first.name}" by ${recentBooks.first.writer}'
        : 'None yet';

    // Breakpoints
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 650;

    // Cover customizer visual options column
    final coverCustomizerColumn = Column(
      crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          'Select dynamic cover theme:',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
        ),
        const SizedBox(height: 8),
        // Gradient grid dots
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
          children: List.generate(AppColors.bookGradients.length, (idx) {
            final isSelected = _selectedColorIndex == idx && _selectedImagePath == null;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedColorIndex = idx;
                  _selectedImagePath = null; // Clear image if selecting color
                });
              },
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppColors.bookGradients[idx],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: [
                    if (isSelected)
                      const BoxShadow(
                        color: AppColors.primaryBlue,
                        blurRadius: 6,
                        spreadRadius: 1,
                      )
                  ],
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        // Local file upload
        SizedBox(
          width: isMobile ? double.infinity : null,
          child: ElevatedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.file_upload_outlined, size: 16),
            label: Text(
              _selectedImagePath == null 
                  ? 'Upload Custom Cover (.jpg, .png)' 
                  : 'Image Selected! Change cover',
              style: const TextStyle(fontSize: 12.5),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? const Color(0xFF1F2937) : const Color(0xFFECEFF1),
              foregroundColor: isDark ? Colors.white : Colors.black87,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
            ),
          ),
        ),
        if (_selectedImagePath != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: isMobile ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 14),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Cover path: ...${_selectedImagePath!.split(Platform.pathSeparator).last}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedImagePath = null;
                    });
                  },
                  child: const Text('Clear', style: TextStyle(color: Colors.red, fontSize: 11)),
                ),
              ],
            ),
          ),
      ],
    );

    // Tip widgets
    final bulkUploadTip = _buildTipBlock(
      context,
      Icons.grid_view_outlined,
      'Bulk Upload?',
      'Switch to spreadsheet mode to add multiple books at once.',
      color: AppColors.primaryBlue,
    );

    final recentTip = _buildTipBlock(
      context,
      Icons.history_outlined,
      'Recently Added',
      'Last entry: $lastAddedText.',
    );

    final helpTip = _buildTipBlock(
      context,
      Icons.help_outline,
      'Need Help?',
      'View the data entry guidelines in the system manual.',
    );

    return Padding(
      padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // MAIN FORM CARD
                  Container(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
                      borderRadius: AppStyles.cardRadius,
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                      boxShadow: AppStyles.cardShadow(isDark),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. BASIC INFORMATION
                        _buildSectionHeader(Icons.info_outline, 'Basic Information'),
                        const SizedBox(height: 16),
                        _buildResponsiveRow(
                          _buildInputField(
                            'Book Name *',
                            'e.g. The Great Gatsby',
                            _nameController,
                            (val) => val == null || val.trim().isEmpty ? 'Book name is required' : null,
                          ),
                          _buildInputField(
                            'Writer Name *',
                            'e.g. F. Scott Fitzgerald',
                            _writerController,
                            (val) => val == null || val.trim().isEmpty ? 'Writer name is required' : null,
                          ),
                          isMobile,
                        ),
                        const SizedBox(height: 16),
                        _buildResponsiveRow(
                          _buildCategoryDropdown(provider, isDark),
                          _buildInputField(
                            'Current Stock *',
                            '0',
                            _stockController,
                            (val) {
                              if (val == null || val.isEmpty) return 'Stock count is required';
                              final num = int.tryParse(val);
                              if (num == null || num < 0) return 'Enter a non-negative integer';
                              return null;
                            },
                            isNumeric: true,
                          ),
                          isMobile,
                        ),
                        const SizedBox(height: 24),

                        // 2. PRICING & INVENTORY
                        _buildSectionHeader(Icons.payments_outlined, 'Pricing & Inventory'),
                        const SizedBox(height: 16),
                        _buildResponsiveRow(
                          _buildInputField(
                            'Cost Price (\$) *',
                            '0.00',
                            _costController,
                            (val) {
                              if (val == null || val.isEmpty) return 'Cost price is required';
                              final num = double.tryParse(val);
                              if (num == null || num < 0) return 'Enter a valid non-negative cost';
                              return null;
                            },
                            isNumeric: true,
                          ),
                          _buildInputField(
                            'Selling Price (\$) (OPTIONAL)',
                            '0.00',
                            _sellingController,
                            (val) {
                              if (val != null && val.trim().isNotEmpty) {
                                final num = double.tryParse(val);
                                if (num == null || num < 0) return 'Enter a valid selling price';
                              }
                              return null;
                            },
                            isNumeric: true,
                          ),
                          isMobile,
                        ),
                        const SizedBox(height: 24),

                        // 3. BOOK COVER DESIGN CUSTOMIZATION (EXTRA)
                        _buildSectionHeader(Icons.color_lens_outlined, 'Visual Style & Cover Image'),
                        const SizedBox(height: 16),
                        
                        isMobile
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Cover Preview Card
                                  Center(
                                    child: Container(
                                      width: 110,
                                      height: 150,
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF1E2633) : const Color(0xFFF3F4F6),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: _selectedImagePath != null && File(_selectedImagePath!).existsSync()
                                            ? Image.file(
                                                File(_selectedImagePath!),
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                decoration: BoxDecoration(
                                                  gradient: AppColors.bookGradients[_selectedColorIndex],
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  _nameController.text.isNotEmpty 
                                                      ? _nameController.text.trim().split(' ').map((e) => e[0]).take(2).join('').toUpperCase()
                                                      : 'BK',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  coverCustomizerColumn,
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cover Preview Card
                                  Container(
                                    width: 110,
                                    height: 150,
                                    decoration: BoxDecoration(
                                      color: isDark ? const Color(0xFF1E2633) : const Color(0xFFF3F4F6),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: _selectedImagePath != null && File(_selectedImagePath!).existsSync()
                                          ? Image.file(
                                              File(_selectedImagePath!),
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              decoration: BoxDecoration(
                                                gradient: AppColors.bookGradients[_selectedColorIndex],
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                _nameController.text.isNotEmpty 
                                                    ? _nameController.text.trim().split(' ').map((e) => e[0]).take(2).join('').toUpperCase()
                                                    : 'BK',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    child: coverCustomizerColumn,
                                  ),
                                ],
                              ),
                        const SizedBox(height: 24),

                        // 4. DESCRIPTION & NOTES
                        _buildSectionHeader(Icons.description_outlined, 'Description & Notes'),
                        const SizedBox(height: 16),
                        _buildInputField(
                          'Book Summary or Internal Admin Notes',
                          'Enter a brief description of the book or any special handling instructions...',
                          _notesController,
                          null,
                          isLongText: true,
                        ),
                        const SizedBox(height: 24),

                        const Divider(),
                        const SizedBox(height: 12),

                        // BOTTOM ACTION BUTTONS
                        isMobile
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    '* Required fields must be completed.',
                                    style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: _resetForm,
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(vertical: 14),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: const Text('Reset'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: _saveForm,
                                          icon: const Icon(Icons.save_outlined, size: 16),
                                          label: const Text('Save Book'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primaryBlue,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 14),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            elevation: 2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    '* Required fields must be completed before saving.',
                                    style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                                  ),
                                  Row(
                                    children: [
                                      OutlinedButton(
                                        onPressed: _resetForm,
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: const Text('Reset Form'),
                                      ),
                                      const SizedBox(width: 12),
                                      ElevatedButton.icon(
                                        onPressed: _saveForm,
                                        icon: const Icon(Icons.save_outlined, size: 18),
                                        label: const Text('Save Book'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primaryBlue,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          elevation: 2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // BOTTOM GLOWING TIP BLOCKS
                  isMobile
                      ? Column(
                          children: [
                            bulkUploadTip,
                            const SizedBox(height: 12),
                            recentTip,
                            const SizedBox(height: 12),
                            helpTip,
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: bulkUploadTip),
                            const SizedBox(width: 16),
                            Expanded(child: recentTip),
                            const SizedBox(width: 16),
                            Expanded(child: helpTip),
                          ],
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Save implementation
  void _saveForm() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<LibraryProvider>(context, listen: false);
      final newBook = Book(
        name: _nameController.text.trim(),
        writer: _writerController.text.trim(),
        category: _selectedCategory,
        stock: int.parse(_stockController.text.trim()),
        costPrice: double.parse(_costController.text.trim()),
        sellingPrice: _sellingController.text.trim().isNotEmpty
            ? double.parse(_sellingController.text.trim())
            : null,
        dateAdded: DateTime.now(),
        description: _notesController.text.trim(),
        coverColorIndex: _selectedColorIndex,
        coverImagePath: _selectedImagePath,
      );

      final success = await provider.addBook(newBook);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Book successfully cataloged!' : 'Failed to save book.'),
            backgroundColor: success ? Colors.green : AppColors.criticalRed,
          ),
        );
        if (success) {
          _resetForm();
          widget.navigateToTab(1); // Navigate back to All Books list
        }
      }
    }
  }

  // Helpers

  Widget _buildResponsiveRow(Widget child1, Widget child2, bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          child1,
          const SizedBox(height: 16),
          child2,
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(child: child1),
          const SizedBox(width: 20),
          Expanded(child: child2),
        ],
      );
    }
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryBlue, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildInputField(
    String label, 
    String placeholder, 
    TextEditingController controller, 
    String? Function(String?)? validator, {
    bool isNumeric = false, 
    bool isLongText = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2633) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            maxLines: isLongText ? 4 : 1,
            keyboardType: isNumeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontSize: 13,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown(LibraryProvider provider, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category/Genre *',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2633) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              dropdownColor: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
              isExpanded: true,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 14,
              ),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedCategory = val;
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
    );
  }

  Widget _buildTipBlock(BuildContext context, IconData icon, String title, String text, {Color? color}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color != null 
            ? color.withOpacity(0.08) 
            : (isDark ? AppColors.darkCardBg : AppColors.lightCardBg),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color != null 
              ? color.withOpacity(0.2) 
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color ?? (isDark ? Colors.white54 : Colors.black54), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color ?? (isDark ? Colors.white70 : Colors.black87),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
