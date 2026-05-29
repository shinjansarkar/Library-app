import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../utils/constants.dart';

class SidebarWidget extends StatelessWidget {
  final int activeIndex;
  final Function(int) onTabSelected;
  final bool isMini;

  const SidebarWidget({
    super.key,
    required this.activeIndex,
    required this.onTabSelected,
    this.isMini = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final lowStockCount = provider.lowStockCount;

    final menuItems = [
      _SidebarItem(
        index: 0,
        label: 'Dashboard',
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard,
      ),
      _SidebarItem(
        index: 1,
        label: 'All Books',
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book,
      ),
      _SidebarItem(
        index: 2,
        label: 'Add Book',
        icon: Icons.add_box_outlined,
        activeIcon: Icons.add_box,
      ),
      _SidebarItem(
        index: 3,
        label: 'Search',
        icon: Icons.search_outlined,
        activeIcon: Icons.search,
      ),
      _SidebarItem(
        index: 4,
        label: 'Low Stock',
        icon: Icons.warning_amber_outlined,
        activeIcon: Icons.warning,
        badgeCount: lowStockCount > 0 ? lowStockCount : null,
      ),
      _SidebarItem(
        index: 5,
        label: 'Settings',
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
      ),
    ];

    return Container(
      width: isMini ? 80.0 : AppStyles.sidebarWidthWide,
      height: double.infinity,
      color: AppColors.darkSidebarBg,
      child: Column(
        crossAxisAlignment: isMini ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          // Header Logo & Branding
          Padding(
            padding: isMini 
                ? const EdgeInsets.symmetric(vertical: 24)
                : const EdgeInsets.fromLTRB(24, 32, 24, 32),
            child: Column(
              crossAxisAlignment: isMini ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                if (isMini)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primaryBlue.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_stories,
                      color: AppColors.primaryBlue,
                      size: 22,
                    ),
                  )
                else
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primaryBlue.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.auto_stories,
                          color: AppColors.primaryBlue,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'LibManager Pro',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                if (!isMini) ...[
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      'System Admin',
                      style: TextStyle(
                        color: AppColors.darkTextSecondary.withOpacity(0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Navigation Menu List
          Expanded(
            child: ListView.builder(
              padding: isMini
                  ? const EdgeInsets.symmetric(horizontal: 10)
                  : const EdgeInsets.symmetric(horizontal: 16),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
                final isActive = activeIndex == item.index;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _SidebarMenuButton(
                    item: item,
                    isActive: isActive,
                    isMini: isMini,
                    onTap: () => onTabSelected(item.index),
                  ),
                );
              },
            ),
          ),

          // Bottom User Profile Card
          Padding(
            padding: isMini ? const EdgeInsets.symmetric(vertical: 16, horizontal: 8) : const EdgeInsets.all(16.0),
            child: isMini
                ? MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Tooltip(
                      message: '${provider.adminName} (${provider.adminRole})',
                      child: _buildAvatar(provider),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.05),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Profile Avatar
                        _buildAvatar(provider),
                        const SizedBox(width: 12),
                        // Profile Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                provider.adminName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                provider.adminRole,
                                style: TextStyle(
                                  color: AppColors.darkTextSecondary.withOpacity(0.8),
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(LibraryProvider provider) {
    if (provider.adminAvatarPath != null && provider.adminAvatarPath!.isNotEmpty) {
      final file = File(provider.adminAvatarPath!);
      if (file.existsSync()) {
        return ClipOval(
          child: Image.file(
            file,
            width: isMini ? 32 : 36,
            height: isMini ? 32 : 36,
            fit: BoxFit.cover,
          ),
        );
      }
    }
    
    // Default beautiful avatar bubble
    return Container(
      width: isMini ? 32 : 36,
      height: isMini ? 32 : 36,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryBlue.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        provider.adminName.isNotEmpty ? provider.adminName[0].toUpperCase() : 'A',
        style: TextStyle(
          color: Colors.white,
          fontSize: isMini ? 12 : 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SidebarItem {
  final int index;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int? badgeCount;

  _SidebarItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badgeCount,
  });
}

class _SidebarMenuButton extends StatefulWidget {
  final _SidebarItem item;
  final bool isActive;
  final bool isMini;
  final VoidCallback onTap;

  const _SidebarMenuButton({
    required this.item,
    required this.isActive,
    required this.onTap,
    this.isMini = false,
  });

  @override
  State<_SidebarMenuButton> createState() => _SidebarMenuButtonState();
}

class _SidebarMenuButtonState extends State<_SidebarMenuButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: widget.isMini
              ? const EdgeInsets.all(12)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.darkSidebarSelected
                : (_isHovered ? Colors.white.withOpacity(0.04) : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: widget.isMini
              ? Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Tooltip(
                      message: widget.item.label,
                      child: Icon(
                        widget.isActive ? widget.item.activeIcon : widget.item.icon,
                        color: widget.isActive ? Colors.white : AppColors.darkTextSecondary,
                        size: 20,
                      ),
                    ),
                    if (widget.item.badgeCount != null)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.criticalRed,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 8,
                            minHeight: 8,
                          ),
                        ),
                      ),
                  ],
                )
              : Row(
                  children: [
                    Icon(
                      widget.isActive ? widget.item.activeIcon : widget.item.icon,
                      color: widget.isActive ? Colors.white : AppColors.darkTextSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        widget.item.label,
                        style: TextStyle(
                          color: widget.isActive ? Colors.white : AppColors.darkTextSecondary,
                          fontSize: 14,
                          fontWeight: widget.isActive ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (widget.item.badgeCount != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.criticalRed,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${widget.item.badgeCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
