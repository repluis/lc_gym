import 'package:flutter_test/flutter_test.dart';
import 'package:gym_rep_app/presentation/theme/app_colors.dart';
import 'package:gym_rep_app/presentation/utils/date_formats.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  group('DateFormats', () {
    test('nombres de días en español, lunes = 1', () {
      expect(DateFormats.weekdayName(1), 'Lunes');
      expect(DateFormats.weekdayName(3), 'Miércoles');
      expect(DateFormats.weekdayName(7), 'Domingo');
    });

    test('cronómetro y cuenta regresiva', () {
      expect(DateFormats.clock(95), '00:01:35');
      expect(DateFormats.clock(3661), '01:01:01');
      expect(DateFormats.countdown(95), '01:35');
      expect(DateFormats.countdown(3661), '1:01:01');
    });
  });

  group('AppColors', () {
    test('nivel del calendario según volumen relativo', () {
      expect(AppColors.heatmapLevel(0, 100), 0);
      expect(AppColors.heatmapLevel(20, 100), 1);
      expect(AppColors.heatmapLevel(50, 100), 2);
      expect(AppColors.heatmapLevel(70, 100), 3);
      expect(AppColors.heatmapLevel(100, 100), 4);
    });

    test('claro y oscuro tienen 5 niveles y 6 colores de gráfica', () {
      for (final tokens in [AppColors.light, AppColors.dark]) {
        expect(tokens.heatmap, hasLength(5));
        expect(tokens.chart, hasLength(6));
        expect(tokens.chartAt(7), tokens.chart[1]);
      }
    });
  });
}
