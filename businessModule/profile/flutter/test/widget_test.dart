import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile_flutter/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.jinn.projecty/profile'),
      (MethodCall call) async {
        switch (call.method) {
          case 'getProfile':
            return <String, Object>{
              'nickname': '测试用户',
              'uid': '10001',
              'bio': '一句话简介',
              'avatarUrl': '',
              'following': 12,
              'followers': 3400,
              'likes': 56000,
            };
          case 'getContents':
            return <Map<String, Object>>[
              <String, Object>{
                'id': 'article-0',
                'title': '第一篇',
                'coverUrl': '',
                'readCount': 100,
              },
            ];
        }
        return null;
      },
    );
  });

  testWidgets('头部展示账号信息与三个 Tab', (WidgetTester tester) async {
    await tester.pumpWidget(const ProfileFlutterApp());
    await tester.pumpAndSettle();

    expect(find.text('测试用户'), findsOneWidget);
    expect(find.text('UID 10001'), findsOneWidget);
    expect(find.text('3400'), findsOneWidget);
    expect(find.text('5.6w'), findsOneWidget);
    expect(find.text('文章'), findsOneWidget);
    expect(find.text('收藏'), findsOneWidget);
    expect(find.text('浏览历史'), findsOneWidget);
    expect(find.text('第一篇'), findsOneWidget);
  });
}
