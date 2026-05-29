import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:library_management/main.dart';
import 'package:library_management/providers/library_provider.dart';

void main() {
  testWidgets('App builds and loads home shell test', (WidgetTester tester) async {
    final provider = LibraryProvider();
    
    await tester.pumpWidget(
      ChangeNotifierProvider<LibraryProvider>.value(
        value: provider,
        child: const LibManagerApp(),
      ),
    );

    // Verify that the desktop sidebar title is rendered correctly
    expect(find.text('LibManager Pro'), findsOneWidget);
  });
}
