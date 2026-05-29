import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/library_provider.dart';
import 'screens/shell_layout.dart';
import 'utils/constants.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  // Ensure Flutter bindings are initialized before platform channels / SQLite FFI
  WidgetsFlutterBinding.ensureInitialized();

  // Create state provider and fetch initial book records from SQLite FFI
  final libraryProvider = LibraryProvider();
  await libraryProvider.fetchBooks();

  runApp(
    ChangeNotifierProvider<LibraryProvider>.value(
      value: libraryProvider,
      child: const LibManagerApp(),
    ),
  );
}

class LibManagerApp extends StatelessWidget {
  const LibManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);

    return MaterialApp(
      title: 'LibManager Pro',
      debugShowCheckedModeBanner: false,
      
      // Theme Mode state linked dynamically to Provider
      themeMode: provider.themeMode,

      // Crisp & Elegant Light Theme
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.lightBg,
        primaryColor: AppColors.primaryBlue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryBlue,
          brightness: Brightness.light,
          primary: AppColors.primaryBlue,
          surface: AppColors.lightCardBg,
          background: AppColors.lightBg,
          onSurface: AppColors.lightTextPrimary,
          onBackground: AppColors.lightTextPrimary,
        ),
        cardTheme: CardTheme(
          color: AppColors.lightCardBg,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: AppStyles.cardRadius,
            side: const BorderSide(color: AppColors.lightBorder),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.lightBorder,
          thickness: 1,
        ),
        textTheme: GoogleFonts.interTextTheme(const TextTheme(
          bodyLarge: TextStyle(color: AppColors.lightTextPrimary),
          bodyMedium: TextStyle(color: AppColors.lightTextSecondary),
          titleLarge: TextStyle(color: AppColors.lightTextPrimary),
        )),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 2,
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
        ),
      ),

      // Rich & Immersive Desktop Dark Theme
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBg,
        primaryColor: AppColors.primaryBlue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryBlue,
          brightness: Brightness.dark,
          primary: AppColors.primaryBlue,
          surface: AppColors.darkCardBg,
          background: AppColors.darkBg,
          onSurface: AppColors.darkTextPrimary,
          onBackground: AppColors.darkTextPrimary,
        ),
        cardTheme: CardTheme(
          color: AppColors.darkCardBg,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: AppStyles.cardRadius,
            side: const BorderSide(color: AppColors.darkBorder),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.darkBorder,
          thickness: 1,
        ),
        textTheme: GoogleFonts.interTextTheme(const TextTheme(
          bodyLarge: TextStyle(color: AppColors.darkTextPrimary),
          bodyMedium: TextStyle(color: AppColors.darkTextSecondary),
          titleLarge: TextStyle(color: AppColors.darkTextPrimary),
        )),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 2,
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
        ),
      ),

      // Main application shell
      home: const ShellLayout(),
    );
  }
}
