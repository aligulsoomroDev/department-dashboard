import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:swe/core/config/supabase_config.dart';
import 'package:swe/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        publishableKey: SupabaseConfig.supabaseAnonKey,
      );
    } catch (_) {}
  });

  testWidgets('DepartmentConnectApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: DepartmentConnectApp()));
    expect(find.byType(DepartmentConnectApp), findsOneWidget);
  });
}
