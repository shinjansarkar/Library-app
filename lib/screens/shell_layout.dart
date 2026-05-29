import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/sidebar.dart';
import '../widgets/header.dart';
import 'dashboard_screen.dart';
import 'all_books_screen.dart';
import 'add_book_screen.dart';
import 'search_screen.dart';
import 'low_stock_screen.dart';
import 'settings_screen.dart';
import '../utils/constants.dart';

class ShellLayout extends StatefulWidget {
  const ShellLayout({super.key});

  @override
  State<ShellLayout> createState() => _ShellLayoutState();
}

class _ShellLayoutState extends State<ShellLayout> {
  int _activeTabIndex = 0;

  // Header Title & Subtitle mapping for tabs
  final List<Map<String, String>> _headerDetails = [
    {
      'title': 'System Overview',
      'subtitle': 'Welcome back. Here is what is happening today.',
    },
    {
      'title': 'Inventory Management',
      'subtitle': 'Manage and monitor your entire library collection.',
    },
    {
      'title': 'Add New Book',
      'subtitle': 'Enter details to catalog a new title into the inventory system.',
    },
    {
      'title': 'Inventory Search',
      'subtitle': 'Search books, authors, or categories in real-time.',
    },
    {
      'title': 'Critical Stock Alerts',
      'subtitle': 'These titles require immediate restocking.',
    },
    {
      'title': 'System Settings',
      'subtitle': 'Configure local database, backup systems, and admin profiles.',
    },
  ];

  void _onTabSelected(int index) {
    setState(() {
      _activeTabIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Breakpoints
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 650;
    final isTablet = screenWidth >= 650 && screenWidth < 1100;
    final isDesktop = screenWidth >= 1100;

    final List<Widget> screens = [
      DashboardScreen(navigateToTab: _onTabSelected),
      AllBooksScreen(navigateToTab: _onTabSelected),
      AddBookScreen(navigateToTab: _onTabSelected),
      SearchScreen(navigateToTab: _onTabSelected),
      const LowStockScreen(),
      const SettingsScreen(),
    ];

    // Determine if we should show search in header (only on Desktop search screen, to prevent crowding elsewhere)
    final showGlobalSearch = _activeTabIndex == 3 && isDesktop;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      
      // Responsive Drawer for Mobile Form Factors
      drawer: isMobile ? Drawer(
        child: SidebarWidget(
          activeIndex: _activeTabIndex,
          onTabSelected: (index) {
            Navigator.pop(context); // Close drawer
            _onTabSelected(index);
          },
        ),
      ) : null,
      
      body: Row(
        children: [
          // 1. Sidebar Navigation Panel - Only visible on Tablet/Desktop
          if (!isMobile)
            SidebarWidget(
              activeIndex: _activeTabIndex,
              onTabSelected: _onTabSelected,
              isMini: isTablet,
            ),
          
          // 2. Main Content shell area
          Expanded(
            child: Column(
              children: [
                // Premium Top App Bar Header
                HeaderWidget(
                  title: _headerDetails[_activeTabIndex]['title']!,
                  subtitle: _headerDetails[_activeTabIndex]['subtitle']!,
                  showSearch: showGlobalSearch,
                  searchHint: 'Search catalog from header...',
                  onSearchChanged: (val) {
                    provider.setSearchQuery(val);
                  },
                  leading: isMobile
                      ? (_activeTabIndex == 2
                          ? IconButton(
                              onPressed: () => _onTabSelected(1),
                              icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              tooltip: 'Back to All Books',
                            )
                          : Builder(
                              builder: (scaffoldContext) {
                                return IconButton(
                                  icon: const Icon(Icons.menu),
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  onPressed: () {
                                    Scaffold.of(scaffoldContext).openDrawer();
                                  },
                                  tooltip: 'Open Navigation Menu',
                                );
                              },
                            ))
                      : (_activeTabIndex == 2
                          ? IconButton(
                              onPressed: () => _onTabSelected(1),
                              icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              tooltip: 'Back to All Books',
                            )
                          : null),
                ),
                
                // Active Screen viewport with smooth IndexedStack transitions
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(_activeTabIndex),
                      child: IndexedStack(
                        index: _activeTabIndex,
                        children: screens,
                      ),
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
}
