import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  group('Windows installer identity', () {
    late Map<String, dynamic> config;

    setUpAll(() {
      config = Map<String, dynamic>.from(
        loadYaml(
              File('windows/packaging/exe/make_config.yaml').readAsStringSync(),
            )
            as Map,
      );
    });

    test('does not reuse the upstream FlClash AppId', () {
      // FlClash's Inno Setup AppId. Sharing it makes Windows treat both
      // products as one installation: Setup reuses FlClash's install folder
      // (UsePreviousAppDir), overwrites its runtime files and replaces its
      // uninstall entry.
      const flClashAppId = '728B3532-C74B-4870-9068-BE70FE12A3E6';
      final appId = (config['app_id'] as String).toUpperCase();

      expect(appId, isNot(flClashAppId));
      expect(
        appId,
        matches(
          RegExp(
            r'^[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}$',
          ),
        ),
      );
    });

    test('installs into its own directory', () {
      expect(config['app_name'], 'QuanClash');
      expect(config['install_dir_name'], r'{autopf64}\QuanClash');
    });
  });
}
