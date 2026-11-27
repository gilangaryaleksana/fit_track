import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows a retry option when saved session loading fails',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'saved-token',
      kLocalUserIdKey: 1,
    });

    await tester.pumpWidget(
      const MaterialApp(home: StartupScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beranda tidak dapat dimuat'), findsOneWidget);
    expect(find.textContaining('Gagal memuat sesi:'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
