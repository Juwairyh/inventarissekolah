import 'package:flutter_test/flutter_test.dart';
import 'package:scan_kartu_nama/models/contact.dart';

void main() {
  group('Contact', () {
    test('fromJson membaca kolom dari server', () {
      final c = Contact.fromJson({
        'id': 5,
        'name': 'Budi Santoso',
        'company': 'CV Maju Jaya',
        'job_title': 'Sales Manager',
        'phone': '0812-3456-7890',
        'email': 'budi@maju.id',
      });

      expect(c.id, 5);
      expect(c.name, 'Budi Santoso');
      expect(c.jobTitle, 'Sales Manager');
      expect(c.address, ''); // kolom yang tidak ada menjadi teks kosong
    });

    test('toJson memakai nama kolom server', () {
      final json = Contact(name: 'Budi', jobTitle: 'Owner').toJson();

      expect(json['name'], 'Budi');
      expect(json['job_title'], 'Owner');
    });
  });
}
