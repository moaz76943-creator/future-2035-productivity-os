import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/care/domain/battery_brand.dart';

void main() {
  group('BatteryBrand enum', () {
    test('has expected values', () {
      expect(BatteryBrand.values, [
        BatteryBrand.xiaomi,
        BatteryBrand.oppo,
        BatteryBrand.samsung,
        BatteryBrand.huawei,
        BatteryBrand.vivo,
        BatteryBrand.other,
      ]);
    });
  });

  group('batteryBrandOf', () {
    group('Xiaomi family', () {
      test('returns xiaomi for xiaomi', () {
        expect(batteryBrandOf('xiaomi'), BatteryBrand.xiaomi);
      });

      test('returns xiaomi for redmi', () {
        expect(batteryBrandOf('redmi'), BatteryBrand.xiaomi);
      });

      test('returns xiaomi for poco', () {
        expect(batteryBrandOf('poco'), BatteryBrand.xiaomi);
      });

      test('case insensitive', () {
        expect(batteryBrandOf('XIAOMI'), BatteryBrand.xiaomi);
        expect(batteryBrandOf('Redmi'), BatteryBrand.xiaomi);
        expect(batteryBrandOf('PoCo'), BatteryBrand.xiaomi);
      });

      test('matches as substring', () {
        expect(batteryBrandOf('Xiaomi Corporation'), BatteryBrand.xiaomi);
        expect(batteryBrandOf('Redmi Note 10'), BatteryBrand.xiaomi);
        expect(batteryBrandOf('POCO F3'), BatteryBrand.xiaomi);
      });
    });

    group('Oppo family', () {
      test('returns oppo for oppo', () {
        expect(batteryBrandOf('oppo'), BatteryBrand.oppo);
      });

      test('returns oppo for realme', () {
        expect(batteryBrandOf('realme'), BatteryBrand.oppo);
      });

      test('returns oppo for oneplus', () {
        expect(batteryBrandOf('oneplus'), BatteryBrand.oppo);
      });

      test('case insensitive', () {
        expect(batteryBrandOf('OPPO'), BatteryBrand.oppo);
        expect(batteryBrandOf('Realme'), BatteryBrand.oppo);
        expect(batteryBrandOf('OnePlus'), BatteryBrand.oppo);
      });

      test('matches as substring', () {
        expect(batteryBrandOf('OPPO Mobile'), BatteryBrand.oppo);
        expect(batteryBrandOf('realme GT'), BatteryBrand.oppo);
        expect(batteryBrandOf('OnePlus 9'), BatteryBrand.oppo);
      });
    });

    group('Samsung', () {
      test('returns samsung for samsung', () {
        expect(batteryBrandOf('samsung'), BatteryBrand.samsung);
      });

      test('case insensitive', () {
        expect(batteryBrandOf('SAMSUNG'), BatteryBrand.samsung);
        expect(batteryBrandOf('Samsung'), BatteryBrand.samsung);
      });

      test('matches as substring', () {
        expect(batteryBrandOf('Samsung Electronics'), BatteryBrand.samsung);
        expect(batteryBrandOf('samsung SM-G991B'), BatteryBrand.samsung);
      });
    });

    group('Huawei family', () {
      test('returns huawei for huawei', () {
        expect(batteryBrandOf('huawei'), BatteryBrand.huawei);
      });

      test('returns huawei for honor', () {
        expect(batteryBrandOf('honor'), BatteryBrand.huawei);
      });

      test('case insensitive', () {
        expect(batteryBrandOf('HUAWEI'), BatteryBrand.huawei);
        expect(batteryBrandOf('Honor'), BatteryBrand.huawei);
      });

      test('matches as substring', () {
        expect(batteryBrandOf('Huawei Technologies'), BatteryBrand.huawei);
        expect(batteryBrandOf('Honor 50'), BatteryBrand.huawei);
      });
    });

    group('Vivo family', () {
      test('returns vivo for vivo', () {
        expect(batteryBrandOf('vivo'), BatteryBrand.vivo);
      });

      test('returns vivo for iqoo', () {
        expect(batteryBrandOf('iqoo'), BatteryBrand.vivo);
      });

      test('case insensitive', () {
        expect(batteryBrandOf('VIVO'), BatteryBrand.vivo);
        expect(batteryBrandOf('IQOO'), BatteryBrand.vivo);
      });

      test('matches as substring', () {
        expect(batteryBrandOf('vivo X70'), BatteryBrand.vivo);
        expect(batteryBrandOf('iQOO 9'), BatteryBrand.vivo);
      });
    });

    group('Other / unknown brands', () {
      test('returns other for unknown brand', () {
        expect(batteryBrandOf('google'), BatteryBrand.other);
        expect(batteryBrandOf('pixel'), BatteryBrand.other);
        expect(batteryBrandOf('nokia'), BatteryBrand.other);
        expect(batteryBrandOf('sony'), BatteryBrand.other);
        expect(batteryBrandOf('motorola'), BatteryBrand.other);
        expect(batteryBrandOf('lg'), BatteryBrand.other);
      });

      test('returns other for empty string', () {
        expect(batteryBrandOf(''), BatteryBrand.other);
      });

      test('returns other for whitespace', () {
        expect(batteryBrandOf('   '), BatteryBrand.other);
      });

      test('returns other for random string', () {
        expect(batteryBrandOf('unknown'), BatteryBrand.other);
        expect(batteryBrandOf('xyz'), BatteryBrand.other);
      });
    });

    group('Priority order (first match wins)', () {
      test('xiaomi checked before oppo', () {
        // If a string somehow contained both, xiaomi would win
        expect(batteryBrandOf('xiaomi oppo'), BatteryBrand.xiaomi);
      });

      test('oppo checked before samsung', () {
        expect(batteryBrandOf('oppo samsung'), BatteryBrand.oppo);
      });

      test('samsung checked before huawei', () {
        expect(batteryBrandOf('samsung huawei'), BatteryBrand.samsung);
      });

      test('huawei checked before vivo', () {
        expect(batteryBrandOf('huawei vivo'), BatteryBrand.huawei);
      });
    });

    group('Edge cases with similar substrings', () {
      test('xiaomi not matched by xiaom', () {
        expect(batteryBrandOf('xiaom'), BatteryBrand.other);
      });

      test('oppo not matched by op', () {
        expect(batteryBrandOf('op'), BatteryBrand.other);
      });

      test('samsung not matched by sam', () {
        expect(batteryBrandOf('sam'), BatteryBrand.other);
      });

      test('huawei not matched by hua', () {
        expect(batteryBrandOf('hua'), BatteryBrand.other);
      });

      test('vivo not matched by vi', () {
        expect(batteryBrandOf('vi'), BatteryBrand.other);
      });
    });
  });
}
