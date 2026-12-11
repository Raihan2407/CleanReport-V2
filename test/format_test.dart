import 'package:flutter_test/flutter_test.dart';

import 'package:cleanreport/format.dart';

void main() {
  group('format tanggal & koordinat', () {
    test('fmtDate memakai singkatan bulan Indonesia', () {
      expect(fmtDate(DateTime(2026, 10, 24)), '24 Okt');
      expect(fmtDate(DateTime(2026, 5, 1)), '1 Mei');
      expect(fmtDate(DateTime(2026, 8, 17)), '17 Agu');
    });

    test('fmtTime memberi nol di depan', () {
      expect(fmtTime(DateTime(2026, 1, 1, 9, 5)), '09:05');
      expect(fmtTime(DateTime(2026, 1, 1, 23, 59)), '23:59');
    });

    test('fmtDateTime menggabungkan tanggal dan jam', () {
      expect(fmtDateTime(DateTime(2026, 10, 24, 9, 30)), '24 Okt, 09:30');
    });

    test('fmtCoord memakai 5 angka desimal', () {
      expect(fmtCoord(0.9167, 104.45), '0.91670, 104.45000');
    });
  });

  group('reportedAgo', () {
    test('hari ini', () {
      final now = DateTime.now();
      expect(reportedAgo(now), startsWith('Dilaporkan hari ini'));
    });

    test('kemarin', () {
      final n = DateTime.now();
      final d = DateTime(n.year, n.month, n.day - 1, 10, 0);
      expect(reportedAgo(d), startsWith('Dilaporkan kemarin'));
    });

    test('3 hari lalu', () {
      final n = DateTime.now();
      final d = DateTime(n.year, n.month, n.day - 3, 10, 0);
      expect(reportedAgo(d), 'Dilaporkan 3 hari lalu');
    });

    test('lebih dari seminggu menampilkan tanggal', () {
      final n = DateTime.now();
      final d = DateTime(n.year, n.month, n.day - 10, 10, 0);
      expect(reportedAgo(d), 'Dilaporkan ${fmtDate(d)}');
    });
  });
}
