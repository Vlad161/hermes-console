// SPDX-License-Identifier: GPL-3.0-only
import 'package:flutter_test/flutter_test.dart';
import 'package:hermes_android/core/models/custom_headers.dart';

void main() {
  group('CustomHeaders.validateName', () {
    test('accepts RFC 7230 tokens', () {
      expect(CustomHeaders.validateName('X-Custom-Header'), isNull);
      expect(CustomHeaders.validateName('CF-Access-Client-Id'), isNull);
      expect(CustomHeaders.validateName('x_underscore'), isNull);
    });

    test('rejects empty, malformed and reserved names', () {
      expect(CustomHeaders.validateName('   '), 'empty');
      expect(CustomHeaders.validateName('bad name'), 'invalid');
      expect(CustomHeaders.validateName('bad:name'), 'invalid');
      expect(CustomHeaders.validateName('Host'), 'reserved');
      expect(CustomHeaders.validateName('cookie'), 'reserved');
      expect(CustomHeaders.validateName('Authorization'), 'reserved');
      expect(CustomHeaders.validateName('X-Hermes-Session-Token'), 'reserved');
    });
  });

  group('CustomHeaders.cloudflareAccess', () {
    test('maps both credentials to the Cloudflare header names', () {
      final headers = CustomHeaders.cloudflareAccess(
        clientId: ' abc.access ',
        clientSecret: 's3cret',
      );
      expect(headers, {
        'CF-Access-Client-Id': 'abc.access',
        'CF-Access-Client-Secret': 's3cret',
      });
    });

    test('drops empty values', () {
      expect(CustomHeaders.cloudflareAccess(clientId: '', clientSecret: ''), {});
      expect(
        CustomHeaders.cloudflareAccess(clientId: 'only-id', clientSecret: ''),
        {'CF-Access-Client-Id': 'only-id'},
      );
    });
  });

  group('CustomHeaders.normalize', () {
    test('trims values, skips empty and invalid entries', () {
      final out = CustomHeaders.normalize({
        ' X-One ': ' value ',
        '': 'orphan',
        'bad name': 'x',
        'Host': 'evil',
        'X-Two': 'v2',
      });
      expect(out, {'X-One': 'value', 'X-Two': 'v2'});
    });
  });

  group('CustomHeaders.sanitize', () {
    test('drops reserved names from stored data', () {
      final out = CustomHeaders.sanitize({
        'CF-Access-Client-Id': 'id',
        'Authorization': 'Bearer x',
        'Host': 'evil',
        'bad name': 'x',
      });
      expect(out, {'CF-Access-Client-Id': 'id'});
    });
  });
}
