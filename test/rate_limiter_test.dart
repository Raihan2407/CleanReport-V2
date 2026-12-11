import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cleanreport/config.dart';
import 'package:cleanreport/services/rate_limiter.dart';

const _key = 'cleanreport.sentAt.v1';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('awalnya boleh mengirim', () async {
    expect(await RateLimiter.canSend(), isTrue);
  });

  test('boleh sampai batas harian, lalu ditolak (PT-07)', () async {
    for (var i = 0; i < AppConfig.dailyLimit; i++) {
      expect(await RateLimiter.canSend(), isTrue,
          reason: 'laporan ke-${i + 1}');
      await RateLimiter.record();
    }
    expect(await RateLimiter.canSend(), isFalse);
  });

  test('catatan lebih dari 24 jam tidak dihitung', () async {
    final old = DateTime.now()
        .subtract(const Duration(hours: 25))
        .millisecondsSinceEpoch
        .toString();
    SharedPreferences.setMockInitialValues({
      _key: List<String>.filled(AppConfig.dailyLimit, old),
    });
    expect(await RateLimiter.canSend(), isTrue);
  });

  test('data rusak diabaikan, tidak crash', () async {
    SharedPreferences.setMockInitialValues({
      _key: <String>['bukan-angka', '', 'abc'],
    });
    expect(await RateLimiter.canSend(), isTrue);
  });
}
