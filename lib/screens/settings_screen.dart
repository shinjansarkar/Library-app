import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/book.dart';
import '../providers/library_provider.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _roleController;
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<LibraryProvider>(context, listen: false);
    _nameController = TextEditingController(text: provider.adminName);
    _roleController = TextEditingController(text: provider.adminRole);
    _avatarPath = provider.adminAvatarPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        dialogTitle: 'Select Profile Picture',
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _avatarPath = result.files.single.path;
        });
      }
    } catch (e) {
      debugPrint("Error picking avatar image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Breakpoints
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;

    // Left Container: Profile Configuration Form
    final profileCard = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: AppStyles.cardRadius,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: AppStyles.cardShadow(isDark),
      ),
      child: Form(
        key: _profileFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.person_outline, color: AppColors.primaryBlue, size: 18),
                SizedBox(width: 8),
                Text(
                  'Librarian Profile',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            
            // Avatar selection
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 46,
                    backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                    backgroundImage: _avatarPath != null && File(_avatarPath!).existsSync()
                        ? FileImage(File(_avatarPath!))
                        : null,
                    child: _avatarPath == null
                        ? Text(
                            _nameController.text.isNotEmpty 
                                ? _nameController.text[0].toUpperCase() 
                                : 'A',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue,
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: FloatingActionButton.small(
                      heroTag: 'change_avatar_btn',
                      onPressed: _pickAvatar,
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.camera_alt, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildTextField('Librarian/Admin Name *', _nameController, (val) => val == null || val.trim().isEmpty ? 'Name required' : null, isDark),
            const SizedBox(height: 16),
            _buildTextField('System Role / Title', _roleController, null, isDark),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (_profileFormKey.currentState!.validate()) {
                    provider.updateAdminProfile(
                      _nameController.text.trim(),
                      _roleController.text.trim().isEmpty 
                          ? 'System Admin' 
                          : _roleController.text.trim(),
                      _avatarPath,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Librarian profile updated!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.save_outlined, size: 16),
                label: const Text('Update Profile Details'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // Right Column: Database Maintenance Cards
    final maintenanceCardsColumn = Column(
      children: [
        // Backup System Card
        Container(
          padding: const EdgeInsets.all(20),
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
              const Row(
                children: [
                  Icon(Icons.backup_outlined, color: Colors.teal, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Database Backup System',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Divider(height: 24),
              const Text(
                'Ensure your library inventory data is secure. Export or restore SQLite backups directly on your local drive.',
                style: TextStyle(fontSize: 12.5, height: 1.4),
              ),
              const SizedBox(height: 20),

              // Export Button
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.download, color: Colors.teal),
                ),
                title: const Text('Export Local Database Backup', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                subtitle: const Text('Save SQLite DB archive to local PC', style: TextStyle(fontSize: 11)),
                trailing: ElevatedButton(
                  onPressed: () async {
                    final path = await provider.exportBackup();
                    if (mounted && path != null) {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Backup Successful'),
                            ],
                          ),
                          content: Text('Your SQLite database backup has been saved successfully to:\n\n$path'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Done'),
                            )
                          ],
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  child: const Text('Backup'),
                ),
              ),
              const Divider(),

              // Import Button
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.upload, color: AppColors.primaryBlue),
                ),
                title: const Text('Restore Database Backup', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                subtitle: const Text('Select a .db backup file to overwrite current data', style: TextStyle(fontSize: 11)),
                trailing: ElevatedButton(
                  onPressed: () async {
                    final success = await provider.importBackup();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success 
                              ? 'Database backup restored successfully! Reloading stats...' 
                              : 'Database restore cancelled or failed.'),
                          backgroundColor: success ? Colors.green : AppColors.criticalRed,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white),
                  child: const Text('Restore'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Maintenance Options Card
        Container(
          padding: const EdgeInsets.all(20),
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
              const Row(
                children: [
                  Icon(Icons.storage_outlined, color: AppColors.criticalRed, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Database Maintenance Options',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Divider(height: 24),
              
              // Restore mock
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Restore Demo Catalog', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('Re-populate the database with preset books.', style: TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => _confirmRestoreMockData(context, provider),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                    ),
                    child: const Text('Restore Mock'),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Wipe catalog
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Wipe Library Catalog', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.criticalRed)),
                        SizedBox(height: 2),
                        Text('Permanently delete all registered books.', style: TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _confirmWipeCatalog(context, provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.criticalRed,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Wipe All'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            isMobile
                ? Column(
                    children: [
                      profileCard,
                      const SizedBox(height: 20),
                      maintenanceCardsColumn,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column
                      Expanded(
                        flex: 3,
                        child: profileCard,
                      ),
                      const SizedBox(width: 20),
                      // Right Column
                      Expanded(
                        flex: 4,
                        child: maintenanceCardsColumn,
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, String? Function(String?)? validator, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2633) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: TextFormField(
            controller: ctrl,
            validator: validator,
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  // --- Double Confirmations ---

  void _confirmRestoreMockData(BuildContext context, LibraryProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 8),
            Text('Confirm Reset Demo Data'),
          ],
        ),
        content: const Text(
          'Warning: This action will restore the original demo books. This will add the pre-defined catalog books back to SQLite.\nDo you wish to proceed?',
          style: TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Simple reload: Wipe & trigger CREATE callback again or drop/recreate
              final db = await DatabaseHelper.instance.database;
              await db.delete('books');
              // Let helper re-insert mock data
              await DatabaseHelper.instance.insertBook(
                Book(
                  name: 'The Midnight Library',
                  writer: 'Matt Haig',
                  category: 'Fiction',
                  costPrice: 18.50,
                  stock: 124,
                  dateAdded: DateTime.now(),
                  description: 'Between life and death there is a library...',
                ),
              );
              await DatabaseHelper.instance.insertBook(
                Book(
                  name: 'Atomic Habits',
                  writer: 'James Clear',
                  category: 'Self-Help',
                  costPrice: 22.00,
                  stock: 12,
                  dateAdded: DateTime.now(),
                  description: 'An easy and proven way to build good habits...',
                ),
              );
              await provider.fetchBooks();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Demo books restored successfully.'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
            child: const Text('Proceed Reset'),
          ),
        ],
      ),
    );
  }

  void _confirmWipeCatalog(BuildContext context, LibraryProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: AppColors.criticalRed),
            SizedBox(width: 8),
            Text('CRITICAL: Clear All Data'),
          ],
        ),
        content: const Text(
          'This is a destructive action. Are you absolutely certain you want to purge every single book and stock record from your local PC storage?\nAll local inventory logs will be lost forever.',
          style: TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Wipe SQLite
              final db = await DatabaseHelper.instance.database;
              await db.delete('books');
              await provider.fetchBooks();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Entire database catalog successfully cleared.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.criticalRed, foregroundColor: Colors.white),
            child: const Text('Yes, Purge Everything'),
          ),
        ],
      ),
    );
  }
}
