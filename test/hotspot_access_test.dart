import 'package:flutter_test/flutter_test.dart';
import 'package:mtandao_ticket/models.dart';
import 'package:mtandao_ticket/routeros/api_client.dart';
import 'package:mtandao_ticket/services/mikhmon_service.dart';

import 'support/fake_router.dart';

void main() {
  group('hôtes, liaisons IP et cookies (routeur simulé)', () {
    test('lister et retirer hôtes, liaisons et cookies', () async {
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

      router.tables['/ip/hotspot/host']!.addAll([
        {'.id': '*H1', 'mac-address': 'AA:BB:CC:11:22:33', 'address': '10.0.0.2', 'authorized': 'true'},
        {'.id': '*H2', 'mac-address': 'AA:BB:CC:11:22:44', 'address': '10.0.0.3', 'bypassed': 'true'},
        {'.id': '*H3', 'mac-address': 'AA:BB:CC:11:22:55', 'address': '10.0.0.4'},
      ]);
      final hosts = await service.hotspotHosts();
      expect(hosts.map((h) => h.status), ['authorized', 'bypassed', 'hotspot']);
      await service.removeHost(hosts.last.id);
      expect(await service.hotspotHosts(), hasLength(2));

      await expectLater(service.addIpBinding(), throwsA(isA<RouterOsException>()));
      await expectLater(service.addIpBinding(mac: 'pas-une-mac'), throwsA(isA<RouterOsException>()));
      await expectLater(
          service.addIpBinding(mac: 'AA:BB:CC:11:22:33', type: 'autre'), throwsA(isA<RouterOsException>()));
      await service.addIpBinding(mac: 'aa:bb:cc:11:22:33', comment: 'patron');
      await service.addIpBinding(address: '10.0.0.9', type: 'blocked');
      final bindings = await service.ipBindings();
      expect(bindings, hasLength(2));
      expect(bindings.first.mac, 'AA:BB:CC:11:22:33');
      expect(bindings.first.type, 'bypassed');
      expect(bindings.first.comment, 'patron');
      expect(bindings.last.type, 'blocked');
      await service.removeIpBinding(bindings.first.id);
      expect(await service.ipBindings(), hasLength(1));

      router.tables['/ip/hotspot/cookie']!
          .add({'.id': '*C1', 'user': 'K1', 'mac-address': 'AA:BB:CC:11:22:33', 'expires-in': '2d'});
      final cookies = await service.hotspotCookies();
      expect(cookies.single.user, 'K1');
      await service.removeCookie(cookies.single.id);
      expect(await service.hotspotCookies(), isEmpty);
    });
  });
}
