import 'package:flutter_test/flutter_test.dart';
import 'package:mtandao_ticket/models.dart';
import 'package:mtandao_ticket/routeros/api_client.dart';
import 'package:mtandao_ticket/services/mikhmon_service.dart';

import 'support/fake_router.dart';

void main() {
  group('pages du hotspot (routeur simulé)', () {
    test('lister, modifier avec copie de l\'original, rétablir, refuser le trop long', () async {
      final router = await FakeRouter.start();
      addTearDown(router.stop);
      final client = RouterOsClient(
        host: '127.0.0.1',
        port: router.port,
        useSsl: false,
        username: 'admin',
        password: 'secret',
        connectTimeout: const Duration(seconds: 2),
        commandTimeout: const Duration(seconds: 5),
      );
      addTearDown(client.close);
      await client.connect();
      final service = MikhmonService(
          client, Session(id: 's', name: 'Wifi', host: '127.0.0.1', username: 'admin'));

      router.tables['/file']!.addAll([
        {'.id': '*F1', 'name': 'hotspot/login.html', 'contents': '<html><body>Bienvenue</body></html>'},
        {'.id': '*F2', 'name': 'hotspot/status.html', 'contents': '<html>état</html>'},
        {'.id': '*F3', 'name': 'hotspot/img/logo.png', 'contents': ''},
        {'.id': '*F4', 'name': 'hotspot/annonce.js', 'contents': '//x'},
        {'.id': '*F5', 'name': 'autre/login.html', 'contents': 'ailleurs'},
      ]);

      final pages = await service.hotspotPages();
      expect(pages.map((p) => p.fileName), ['login.html', 'status.html']);

      await expectLater(service.readHotspotPage('../x.html'), throwsA(isA<RouterOsException>()));
      await expectLater(service.readHotspotPage('hotspot/absente.html'), throwsA(isA<RouterOsException>()));

      var page = await service.readHotspotPage('hotspot/login.html');
      expect(page.readable, isTrue);
      expect(page.hasBackup, isFalse);

      await service.saveHotspotPage('hotspot/login.html', '<html><body>Salut</body></html>');
      page = await service.readHotspotPage('hotspot/login.html');
      expect(page.contents, contains('Salut'));
      expect(page.hasBackup, isTrue);
      final backup = await service.readHotspotPage('hotspot/login.html.avant-edition');
      expect(backup.contents, contains('Bienvenue'));

      // Une seconde modification ne remplace pas la copie de l'original.
      await service.saveHotspotPage('hotspot/login.html', '<html><body>Re-salut</body></html>');
      expect((await service.readHotspotPage('hotspot/login.html.avant-edition')).contents, contains('Bienvenue'));

      await expectLater(service.saveHotspotPage('hotspot/login.html', ' '), throwsA(isA<RouterOsException>()));
      await expectLater(
          service.saveHotspotPage('hotspot/login.html', 'x' * (MikhmonService.pageMaxBytes + 1)),
          throwsA(isA<RouterOsException>()));

      await service.restoreHotspotPage('hotspot/login.html');
      page = await service.readHotspotPage('hotspot/login.html');
      expect(page.contents, contains('Bienvenue'));
      expect(page.hasBackup, isFalse);
      await expectLater(service.restoreHotspotPage('hotspot/login.html'), throwsA(isA<RouterOsException>()));
    });
  });
}
