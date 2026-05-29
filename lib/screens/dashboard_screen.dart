import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/library_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/book_cover.dart';
import '../utils/constants.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int) navigateToTab;

  const DashboardScreen({
    super.key,
    required this.navigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final totalBooks = provider.totalBooksCount;
    final totalStock = provider.totalStockCount;
    final totalWriters = provider.totalWritersCount;
    final lowStock = provider.lowStockCount;

    // Breakpoints
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 650;
    final isTablet = screenWidth >= 650 && screenWidth < 1100;

    // Pre-build Stat Cards
    final totalBooksCard = StatCard(
      title: 'Total Books',
      value: NumberFormat('#,###').format(totalBooks),
      subtitle: 'Titles in Catalog',
      icon: Icons.library_books,
      color: AppColors.primaryBlue,
      backgroundColor: AppColors.primaryBlue.withOpacity(0.12),
      trendText: '+2.4%',
      isTrendPositive: true,
    );

    final totalStockCard = StatCard(
      title: 'Total Stock',
      value: NumberFormat('#,###').format(totalStock),
      subtitle: 'Active inventory',
      icon: Icons.inventory_2,
      color: Colors.teal,
      backgroundColor: Colors.teal.withOpacity(0.12),
      trendText: 'Active',
      isTrendPositive: true,
    );

    final totalWritersCard = StatCard(
      title: 'Total Writers',
      value: NumberFormat('#,###').format(totalWriters),
      subtitle: 'Authors cataloged',
      icon: Icons.person_outline,
      color: Colors.indigo,
      backgroundColor: Colors.indigo.withOpacity(0.12),
      trendText: 'Verified',
      isTrendPositive: true,
    );

    final lowStockCard = StatCard(
      title: 'Low Stock Alerts',
      value: '$lowStock',
      subtitle: lowStock > 0 ? 'Requires attention' : 'Inventory optimal',
      icon: Icons.warning_amber,
      color: lowStock > 0 ? AppColors.criticalRed : Colors.green,
      backgroundColor: lowStock > 0 
          ? AppColors.criticalRed.withOpacity(0.12)
          : Colors.green.withOpacity(0.12),
      trendText: lowStock > 0 ? 'Action Required' : 'Healthy',
      isTrendPositive: lowStock == 0,
    );

    // Responsive Stats Layout (Grid on Mobile/Tablet, Row on Desktop)
    Widget statsWidget;
    if (isMobile) {
      statsWidget = Column(
        children: [
          Row(
            children: [
              Expanded(child: totalBooksCard),
              const SizedBox(width: 12),
              Expanded(child: totalStockCard),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: totalWritersCard),
              const SizedBox(width: 12),
              Expanded(child: lowStockCard),
            ],
          ),
        ],
      );
    } else if (isTablet) {
      statsWidget = Column(
        children: [
          Row(
            children: [
              Expanded(child: totalBooksCard),
              const SizedBox(width: 16),
              Expanded(child: totalStockCard),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: totalWritersCard),
              const SizedBox(width: 16),
              Expanded(child: lowStockCard),
            ],
          ),
        ],
      );
    } else {
      statsWidget = Row(
        children: [
          Expanded(child: totalBooksCard),
          const SizedBox(width: 16),
          Expanded(child: totalStockCard),
          const SizedBox(width: 16),
          Expanded(child: totalWritersCard),
          const SizedBox(width: 16),
          Expanded(child: lowStockCard),
        ],
      );
    }

    // Pre-build Bento Grid Cards
    final categoryCard = _buildCategoryDistributionCard(context, provider);
    final lowStockCardWidget = _buildCriticalLowStockCard(context, provider);
    final recentlyAddedCard = _buildRecentlyAddedBooksCard(context, provider);
    final lendingActivityCard = _buildLendingActivityCard(context);

    // Main body content layout
    final bodyContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dashboard top actions
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox.shrink(),
            ElevatedButton.icon(
              onPressed: () => navigateToTab(2), // Navigate to Add Book tab
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Register New Book'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12 : 18, 
                  vertical: isMobile ? 10 : 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
              ),
            ),
          ],
        ),
        SizedBox(height: isMobile ? 16 : 24),

        // 1. STATS SECTION
        statsWidget,
        SizedBox(height: isMobile ? 16 : 24),

        // 2. BENTO GRID LAYOUT SECTION
        if (isMobile || isTablet)
          Column(
            children: [
              SizedBox(
                height: 300,
                width: double.infinity,
                child: categoryCard,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 280,
                width: double.infinity,
                child: lowStockCardWidget,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 340,
                width: double.infinity,
                child: recentlyAddedCard,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 280,
                width: double.infinity,
                child: lendingActivityCard,
              ),
            ],
          )
        else
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column: Category Distribution & Critical Low Stock
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      // Category Distribution Card
                      Expanded(
                        flex: 6,
                        child: categoryCard,
                      ),
                      const SizedBox(height: 16),
                      // Critical Low Stock Alerts Card
                      Expanded(
                        flex: 5,
                        child: lowStockCardWidget,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Right Column: Recently Added & Trend Chart
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      // Recently Added Books
                      Expanded(
                        flex: 6,
                        child: recentlyAddedCard,
                      ),
                      const SizedBox(height: 16),
                      // Inventory Activity / Trend
                      Expanded(
                        flex: 5,
                        child: lendingActivityCard,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
      child: isMobile || isTablet
          ? bodyContent
          : SizedBox(
              height: MediaQuery.of(context).size.height - AppStyles.headerHeightTall - 56, // Fits viewport exactly on desktop
              child: bodyContent,
            ),
    );
  }

  // Helper Card Builders

  Widget _buildCategoryDistributionCard(BuildContext context, LibraryProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final distribution = provider.categoryDistribution;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: AppStyles.cardRadius,
        boxShadow: AppStyles.cardShadow(isDark),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Distribution',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: distribution.isEmpty
                ? const Center(child: Text('No book data cataloged yet.'))
                : Row(
                    children: [
                      // Ring Chart Visualizer
                      Expanded(
                        flex: 5,
                        child: Center(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 130,
                                height: 130,
                                child: CustomPaint(
                                  painter: RingChartPainter(
                                    data: distribution,
                                    isDark: isDark,
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${provider.totalBooksCount}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Total Items',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Legend Indicators
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: distribution.entries.take(4).map((entry) {
                              final index = distribution.keys.toList().indexOf(entry.key);
                              final color = _getLegendColor(index);
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        entry.key,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '${entry.value.toStringAsFixed(0)}%',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCriticalLowStockCard(BuildContext context, LibraryProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lowStock = provider.lowStockBooks;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: AppStyles.cardRadius,
        boxShadow: AppStyles.cardShadow(isDark),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Critical Low Stock',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (lowStock.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${lowStock.length} Alerts',
                    style: const TextStyle(
                      color: AppColors.criticalRed,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: lowStock.isEmpty
                ? const Center(
                    child: Text(
                      'All titles are adequately stocked.',
                      style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
                    ),
                  )
                : ListView.builder(
                    itemCount: lowStock.take(3).length,
                    itemBuilder: (context, index) {
                      final book = lowStock[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.criticalRedBg.withOpacity(isDark ? 0.05 : 0.6),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.criticalRed.withOpacity(0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppColors.criticalRed.withOpacity(0.8),
                              size: 18,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'ID: ${book.id ?? 'N/A'} • Writer: ${book.writer}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.criticalRed,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${book.stock} left',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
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

  Widget _buildRecentlyAddedBooksCard(BuildContext context, LibraryProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recentlyAdded = provider.recentlyAddedBooks;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: AppStyles.cardRadius,
        boxShadow: AppStyles.cardShadow(isDark),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recently Added Books',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => navigateToTab(1), // All books
                child: const Text('View All', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: recentlyAdded.isEmpty
                ? const Center(child: Text('No books added recently.'))
                : ListView.builder(
                    itemCount: recentlyAdded.take(4).length, // Limits to fit height nicely
                    itemBuilder: (context, index) {
                      final book = recentlyAdded[index];
                      final formattedDate = DateFormat('MMM dd, yyyy').format(book.dateAdded);
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          children: [
                            BookCoverWidget(
                              book: book,
                              width: 32,
                              height: 44,
                              showText: false,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    book.writer,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Category Badge - Hide on very small screens to fit date
                            if (MediaQuery.of(context).size.width > 400)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  book.category,
                                  style: const TextStyle(
                                    color: AppColors.primaryBlue,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 12),
                            // Stock Count
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${book.stock} Units',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: book.stock < 5 ? AppColors.criticalRed : (isDark ? Colors.white : Colors.black),
                                  ),
                                ),
                                Text(
                                  formattedDate,
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ],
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

  Widget _buildLendingActivityCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: AppStyles.cardRadius,
        boxShadow: AppStyles.cardShadow(isDark),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Lending Activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '+12.5%',
                  style: TextStyle(
                    color: AppColors.successText,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar(context, 'Mon', 0.4),
                _buildBar(context, 'Tue', 0.5),
                _buildBar(context, 'Wed', 0.35),
                _buildBar(context, 'Thu', 0.6),
                _buildBar(context, 'Fri', 0.95, isPeak: true), 
                _buildBar(context, 'Sat', 0.7),
                _buildBar(context, 'Sun', 0.2),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Peak Day: Friday',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              Text(
                'Weekly: +12.5%',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBar(BuildContext context, String label, double heightPercent, {bool isPeak = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final barHeight = constraints.maxHeight * heightPercent;
              return Container(
                width: 14,
                height: barHeight,
                decoration: BoxDecoration(
                  color: isPeak ? AppColors.primaryBlue : (isDark ? const Color(0xFF263346) : const Color(0xFFE5E8EB)),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }

  Color _getLegendColor(int index) {
    const colors = [
      AppColors.primaryBlue,
      Colors.teal,
      Colors.indigo,
      Colors.orange,
      Colors.purple,
      Colors.pink,
    ];
    return colors[index % colors.length];
  }
}

// Custom Painter for Ring Chart
class RingChartPainter extends CustomPainter {
  final Map<String, double> data;
  final bool isDark;

  RingChartPainter({required this.data, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - paint.strokeWidth) / 2;

    double startAngle = -3.14159 / 2; // Start from top
    int index = 0;

    final colors = [
      AppColors.primaryBlue,
      Colors.teal,
      Colors.indigo,
      Colors.orange,
      Colors.purple,
      Colors.pink,
    ];

    if (data.isEmpty) {
      paint.color = isDark ? AppColors.darkBorder : AppColors.lightBorder;
      canvas.drawCircle(center, radius, paint);
      return;
    }

    data.forEach((category, percentage) {
      final sweepAngle = (percentage / 100) * 2 * 3.14159;
      paint.color = colors[index % colors.length];
      
      // Draw background segment with slight gap for spacing
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + 0.05,
        sweepAngle - 0.1,
        false,
        paint,
      );

      startAngle += sweepAngle;
      index++;
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
