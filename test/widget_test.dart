// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // <-- THAY THẾ MyApp() BẰNG GymApp() HOẶC TÊN WIDGET ROOT THỰC TẾ -->
    await tester.pumpWidget(const GymApp()); // Sử dụng GymApp thay vì MyApp

    // Verify that our counter starts at 0.
    // Lưu ý: Widget test này đang kiểm tra widget gốc của ứng dụng ban đầu
    // (counter demo). Nếu bạn đã thay đổi main.dart để điều hướng tới LoginScreen
    // hoặc HomeScreen, bạn cần cập nhật lại widget test này để phản ánh giao diện
    // hiện tại hoặc viết lại test cho màn hình Login/Home.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
