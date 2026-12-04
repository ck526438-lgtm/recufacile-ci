import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:recufacile_ci/models/models.dart';
import 'package:recufacile_ci/services/pdf_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
  });

  test('le PDF est généré et commence par l\'en-tête PDF', () async {
    final receipt = Receipt(
      number: 'RC-000042',
      createdAt: DateTime(2026, 1, 2, 9, 30),
      customerName: 'Awa Koné',
      items: const [
        ReceiptItem(name: 'Sac de riz', quantity: 2, unitPrice: 15000),
        ReceiptItem(name: 'Huile 1 L', quantity: 3, unitPrice: 1250),
      ],
      discount: 1000,
      paymentMethod: PaymentMethod.wave,
    );
    const merchant = Merchant(businessName: 'Boutique Awa', phone: '07 00 00 00 00', address: 'Abidjan');

    final bytes = await PdfService.build(receipt, merchant);

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('un reçu très long reste générable (pagination)', () async {
    final receipt = Receipt(
      number: 'RC-000043',
      createdAt: DateTime(2026, 1, 2),
      customerName: 'Client comptant',
      items: List.generate(
        80,
        (i) => ReceiptItem(name: 'Article $i', quantity: 1, unitPrice: 500 + i),
      ),
    );

    final bytes = await PdfService.build(receipt, const Merchant(businessName: 'Boutique'));
    expect(bytes.length, greaterThan(1000));
  });
}
