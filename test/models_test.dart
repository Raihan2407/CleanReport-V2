import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:cleanreport/models.dart';

Report _report({
  String id = 'report-8x2kq',
  ReportStatus status = ReportStatus.received,
  bool anonymous = true,
  String reporterName = '',
  List<StatusEntry> history = const [],
}) =>
    Report(
      id: id,
      userId: 'u1',
      category: 'Plastik & Liar',
      lat: 0.9167,
      lng: 104.45,
      addressTitle: 'Jl. Contoh',
      photo: 'foto.jpg',
      createdAt: DateTime(2026, 10, 24, 9, 30),
      anonymous: anonymous,
      reporterName: reporterName,
      status: status,
      history: history,
    );

void main() {
  group('statusFromName', () {
    test('nama valid dikenali', () {
      expect(statusFromName('inProgress'), ReportStatus.inProgress);
      expect(statusFromName('done'), ReportStatus.done);
      expect(statusFromName('rejected'), ReportStatus.rejected);
    });

    test('null atau tidak dikenal kembali ke received', () {
      expect(statusFromName(null), ReportStatus.received);
      expect(statusFromName('asal'), ReportStatus.received);
    });
  });

  group('Report', () {
    test('code memakai 5 karakter terakhir huruf besar', () {
      expect(_report(id: 'report-8x2kq').code, '#CR-8X2KQ');
    });

    test('code untuk id pendek tidak error', () {
      expect(_report(id: 'ab').code, '#CR-AB');
    });

    test('reporterLabel: anonim atau nama kosong -> "Anonim"', () {
      expect(_report(anonymous: true, reporterName: 'Budi').reporterLabel,
          'Anonim');
      expect(_report(anonymous: false, reporterName: '   ').reporterLabel,
          'Anonim');
    });

    test('reporterLabel memakai nama bila tidak anonim', () {
      expect(_report(anonymous: false, reporterName: ' Budi ').reporterLabel,
          'Budi');
    });

    test('pillLabel selain done = label status', () {
      expect(_report().pillLabel, 'Laporan Diterima');
    });

    test('pillLabel done memuat tanggal selesai dari riwayat terakhir', () {
      final r = _report(status: ReportStatus.done, history: [
        StatusEntry(
            status: ReportStatus.received, at: DateTime(2026, 10, 24, 9, 30)),
        StatusEntry(
            status: ReportStatus.done, at: DateTime(2026, 10, 26, 8, 0)),
      ]);
      expect(r.pillLabel, 'Sudah Bersih • 26 Okt');
    });

    test('categoryInfo fallback ke kategori pertama bila tidak dikenal', () {
      final r = Report(
        id: 'x',
        userId: 'u',
        category: 'tidak ada',
        lat: 0,
        lng: 0,
        addressTitle: '',
        photo: '',
        createdAt: DateTime(2026),
      );
      expect(r.categoryInfo.name, trashCategories.first.name);
    });
  });

  group('Serialisasi JSON', () {
    test('toJson -> fromJson mempertahankan data', () {
      final original = _report(
        status: ReportStatus.inProgress,
        anonymous: false,
        reporterName: 'Budi',
        history: [
          StatusEntry(
              status: ReportStatus.received, at: DateTime(2026, 10, 24, 9, 30)),
          StatusEntry(
              status: ReportStatus.inProgress,
              at: DateTime(2026, 10, 24, 11, 0),
              note: 'Menuju lokasi'),
        ],
      );
      final json = jsonDecode(jsonEncode(original.toJson()));
      final copy = Report.fromJson(json as Map<String, dynamic>);

      expect(copy.id, original.id);
      expect(copy.category, original.category);
      expect(copy.lat, original.lat);
      expect(copy.lng, original.lng);
      expect(copy.status, ReportStatus.inProgress);
      expect(copy.reporterName, 'Budi');
      expect(copy.anonymous, false);
      expect(copy.createdAt, original.createdAt);
      expect(copy.history.length, 2);
      expect(copy.history.last.note, 'Menuju lokasi');
    });

    test('fromJson dari map kosong tidak crash dan memakai nilai default', () {
      final r = Report.fromJson(<String, dynamic>{});
      expect(r.id, '');
      expect(r.status, ReportStatus.received);
      expect(r.anonymous, true);
      expect(r.history.length, 1);
      expect(r.history.first.status, ReportStatus.received);
    });

    test('fromJson menerima angka int pada lat/lng', () {
      final r = Report.fromJson({'lat': 1, 'lng': 104, 'createdAt': 0});
      expect(r.lat, 1.0);
      expect(r.lng, 104.0);
    });
  });

  group('Kategori sampah', () {
    test('ada empat kategori sesuai proposal', () {
      expect(trashCategories.length, 4);
      expect(trashCategories.map((c) => c.name), contains('Berbau / Bangkai'));
    });
  });
}
