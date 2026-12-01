import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:worth/app/app.dart';

void main() {
  testWidgets('Worth design preview loads', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WorthApp()));

    await tester.pumpAndSettle();

    expect(find.text('worth.'), findsOneWidget);
    expect(find.text('SAFE TO SPEND TODAY'), findsOneWidget);
    expect(find.text('\u20B9243.00'), findsOneWidget);
  });
}
