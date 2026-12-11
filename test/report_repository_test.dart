import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cleanreport/models.dart';
import 'package:cleanreport/services/report_repository.dart';

const _kReports = 'cleanreport.reports.v1';

/// Pengujian LocalReportRepository (mode lokal) tanpa HP dan tanpa Firebase.
/// Mencakup PU-08, PU-10, PU-11, PT-02 dan penghapusan laporan.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late File photo;
  late LocalReportRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tmp = Directory.systemTemp.createTempSync('cleanreport_test_');
    photo = File('${tmp.path}/foto.jpg')..writeAsBytesSync([1, 2, 3, 4]);

    // path_provider dialihkan ke folder sementara.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tmp.path,
    );
    repo = LocalReportRepository();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'), null);
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  ReportDraft draft({double lat = 0.9167, double lng = 104.45}) {
    return ReportDraft(
      photoPath: photo.path,
      lat: lat,
      lng: lng,
      addressTitle: 'Jl. Contoh',
      addressSub: 'Tanjung Pinang',
    )..category = 'Plastik & Liar';
  }

  Report stored({
    required String id,
    required double lat,
    required ReportStatus status,
  }) {
    return Report(
      id: id,
      userId: 'local-x',
      category: 'Plastik & Liar',
      lat: lat,
      lng: 104.45,
      addressTitle: 'Jl. Contoh',
      photo: '',
      createdAt: DateTime(2026, 10, 24),
      status: status,
    );
  }

  Future<void> seed(List<Report> reports) async {
    SharedPreferences.setMockInitialValues({
      _kReports: jsonEncode(reports.map((r) => r.toJson()).toList()),
    });
  }

  test('PU-11: belum ada laporan -> daftar kosong', () async {
    expect(await repo.load(), isEmpty);
  });

  test('PU-08: submit menyimpan laporan berstatus "received"', () async {
    final r = await repo.submit(draft());

    expect(r.status, ReportStatus.received);
    expect(r.category, 'Plastik & Liar');
    expect(r.history.length, 1);
    expect(r.history.first.status, ReportStatus.received);
    // Foto disalin ke penyimpanan aplikasi.
    expect(File(r.photo).existsSync(), isTrue);
  });

  test('PU-10: laporan yang tersimpan muncul di load()', () async {
    final r = await repo.submit(draft());
    final list = await repo.load();

    expect(list.length, 1);
    expect(list.first.id, r.id);
  });

  test('kirim ulang draft yang sama tidak menggandakan data', () async {
    final d = draft();
    await repo.submit(d);
    await repo.submit(d); // id draft dipakai ulang

    expect((await repo.load()).length, 1);
  });

  test('laporan terbaru berada di urutan pertama', () async {
    final first = await repo.submit(draft());
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = await repo.submit(draft());

    final list = await repo.load();
    expect(list.map((r) => r.id), [second.id, first.id]);
  });

  test('data tersimpan yang rusak tidak membuat aplikasi crash', () async {
    SharedPreferences.setMockInitialValues({_kReports: '{bukan json'});
    expect(await repo.load(), isEmpty);
  });

  test('PT-02: nearby hanya memuat laporan aktif dalam radius', () async {
    await seed([
      // ~11 m dari titik acuan: aktif -> harus muncul
      stored(id: 'dekat', lat: 0.9168, status: ReportStatus.received),
      // ~11 m tetapi sudah selesai -> tidak boleh muncul
      stored(id: 'selesai', lat: 0.9168, status: ReportStatus.done),
      // ~11 m tetapi ditolak -> tidak boleh muncul
      stored(id: 'ditolak', lat: 0.9168, status: ReportStatus.rejected),
      // ~1,1 km -> di luar radius 150 m
      stored(id: 'jauh', lat: 0.9267, status: ReportStatus.received),
    ]);

    final near = await repo.nearby(0.9167, 104.45, 150);

    expect(near.map((p) => p.id), ['dekat']);
    expect(near.first.distance, lessThan(150));
  });

  test('delete menghapus laporan dan berkas fotonya', () async {
    final r = await repo.submit(draft());
    expect(File(r.photo).existsSync(), isTrue);

    await repo.delete(r);

    expect(await repo.load(), isEmpty);
    expect(File(r.photo).existsSync(), isFalse);
  });

  test('newId menghasilkan id berbeda pada pemanggilan berurutan', () async {
    final a = repo.newId();
    await Future<void>.delayed(const Duration(milliseconds: 2));
    final b = repo.newId();
    expect(a, isNot(b));
  });
}
