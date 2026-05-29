import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../models/book.dart';
import '../widgets/book_cover.dart';
import '../utils/constants.dart';

class LowStockScreen extends StatefulWidget {
  const LowStockScreen({super.key});

  @override
  State<LowStockScreen> createState() => _LowStockScreenState();
}

class _LowStockScreenState extends State<LowStockScreen> {
  // Store controllers for stock quantity text edits
  final Map<int, TextEditingController> _controllers = {};

  @override
  void dispose() {
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  TextEditingController _getControllerForBook(Book book) {
    if (!_controllers.containsKey(book.id)) {
      _controllers[book.id!] = TextEditingController(text: book.stock.toString());
    }
    return _controllers[book.id!]!;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lowStockBooks = provider.lowStockBooks;

    // Breakpoints
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 650;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Badge Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: lowStockBooks.isNotEmpty ? AppColors.criticalRedBg : AppColors.successBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: lowStockBooks.isNotEmpty ? AppColors.criticalRed.withOpacity(0.3) : AppColors.successIcon.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      lowStockBooks.isNotEmpty ? Icons.error_outline : Icons.check_circle_outline,
                      color: lowStockBooks.isNotEmpty ? AppColors.criticalRed : AppColors.successText,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      lowStockBooks.isNotEmpty 
                          ? '${lowStockBooks.length} Titles Critical'
                          : 'Inventory Healthy',
                      style: TextStyle(
                        color: lowStockBooks.isNotEmpty ? AppColors.criticalRedText : AppColors.successText,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Catalog Content
          Expanded(
            child: lowStockBooks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: AppColors.successIcon,
                            size: 48,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'All items fully stocked!',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'No critical low stock warnings in the local registry database.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: lowStockBooks.length,
                    itemBuilder: (context, index) {
                      final book = lowStockBooks[index];
                      final ctrl = _getControllerForBook(book);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
                          borderRadius: AppStyles.cardRadius,
                          border: Border.all(
                            color: AppColors.criticalRed.withOpacity(0.2),
                          ),
                          boxShadow: AppStyles.cardShadow(isDark),
                        ),
                        child: isMobile
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // 1. Cover
                                      BookCoverWidget(
                                        book: book,
                                        width: 50,
                                        height: 70,
                                        showText: false,
                                      ),
                                      const SizedBox(width: 12),
                                      // 2. Metadata details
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
                                              'by ${book.writer} • Genre: ${book.category}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppColors.criticalRedBg,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                book.stock == 0 ? 'OUT OF STOCK' : 'ONLY ${book.stock} UNITS LEFT',
                                                style: const TextStyle(
                                                  color: AppColors.criticalRedText,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      // 3. Quick stock count adjuster
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove_circle_outline, size: 20),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: book.stock > 0 
                                                ? () async {
                                                    final updated = book.copyWith(stock: book.stock - 1);
                                                    await provider.updateBook(updated);
                                                    ctrl.text = (book.stock - 1).toString();
                                                  }
                                                : null,
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            width: 44,
                                            height: 32,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: isDark ? const Color(0xFF1E2633) : const Color(0xFFF3F4F6),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                            ),
                                            child: TextField(
                                              controller: ctrl,
                                              keyboardType: TextInputType.number,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(
                                                border: InputBorder.none,
                                                contentPadding: EdgeInsets.zero,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: const Icon(Icons.add_circle_outline, size: 20),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: () async {
                                              final updated = book.copyWith(stock: book.stock + 1);
                                              await provider.updateBook(updated);
                                              ctrl.text = (book.stock + 1).toString();
                                            },
                                          ),
                                        ],
                                      ),
                                      // 4. Save/Replenish Button
                                      ElevatedButton.icon(
                                        onPressed: () async {
                                          final inputVal = int.tryParse(ctrl.text.trim());
                                          if (inputVal != null && inputVal >= 0) {
                                            final updated = book.copyWith(stock: inputVal);
                                            final success = await provider.updateBook(updated);
                                            if (mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(success 
                                                      ? 'Stock for "${book.name}" replenished to $inputVal!' 
                                                      : 'Failed to update stock.'),
                                                  backgroundColor: success ? Colors.green : AppColors.criticalRed,
                                                ),
                                              );
                                            }
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Please enter a valid stock number.'),
                                                backgroundColor: AppColors.criticalRed,
                                              ),
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.check, size: 12),
                                        label: const Text('Update', style: TextStyle(fontSize: 12)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primaryBlue,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  // 1. Cover
                                  BookCoverWidget(
                                    book: book,
                                    width: 50,
                                    height: 70,
                                    showText: false,
                                  ),
                                  const SizedBox(width: 16),

                                  // 2. Metadata details
                                  Expanded(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          book.name,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'by ${book.writer} • Genre: ${book.category}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.criticalRedBg,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            book.stock == 0 ? 'OUT OF STOCK' : 'ONLY ${book.stock} UNITS LEFT',
                                            style: const TextStyle(
                                              color: AppColors.criticalRedText,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),

                                  // 3. Quick stock count adjuster
                                  Expanded(
                                    flex: 2,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove_circle_outline),
                                          onPressed: book.stock > 0 
                                              ? () async {
                                                  final updated = book.copyWith(stock: book.stock - 1);
                                                  await provider.updateBook(updated);
                                                  ctrl.text = (book.stock - 1).toString();
                                                }
                                              : null,
                                        ),
                                        // Counter text input
                                        Container(
                                          width: 50,
                                          height: 36,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: isDark ? const Color(0xFF1E2633) : const Color(0xFFF3F4F6),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                          ),
                                          child: TextField(
                                            controller: ctrl,
                                            keyboardType: TextInputType.number,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                            decoration: const InputDecoration(
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              disabledBorder: InputBorder.none,
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.add_circle_outline),
                                          onPressed: () async {
                                            final updated = book.copyWith(stock: book.stock + 1);
                                            await provider.updateBook(updated);
                                            ctrl.text = (book.stock + 1).toString();
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),

                                  // 4. Save/Replenish Button
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      final inputVal = int.tryParse(ctrl.text.trim());
                                      if (inputVal != null && inputVal >= 0) {
                                        final updated = book.copyWith(stock: inputVal);
                                        final success = await provider.updateBook(updated);
                                        if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(success 
                                                  ? 'Stock for "${book.name}" replenished to $inputVal!' 
                                                  : 'Failed to update stock.'),
                                              backgroundColor: success ? Colors.green : AppColors.criticalRed,
                                            ),
                                          );
                                        }
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Please enter a valid stock number.'),
                                            backgroundColor: AppColors.criticalRed,
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.check, size: 14),
                                    label: const Text('Update'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
