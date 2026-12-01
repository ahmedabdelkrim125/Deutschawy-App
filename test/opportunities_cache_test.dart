import 'dart:convert';

import 'package:deutschawy/feat/opportunities/data/models/opportunity_filters.dart';
import 'package:deutschawy/feat/opportunities/data/repo/opportunities_repo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'remote openings persist in cache across repository instances',
    () async {
      SharedPreferences.setMockInitialValues({});
      var networkRequests = 0;
      final firstRepo = OpportunitiesRepo(
        client: MockClient((_) async {
          networkRequests++;
          return http.Response(
            jsonEncode({'jobs': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      await firstRepo.fetchRemote(
        field: RemoteField.callCenter,
        withinDays: 30,
        egyptOnly: false,
      );
      firstRepo.close();

      final secondRepo = OpportunitiesRepo(
        client: MockClient((_) async {
          networkRequests++;
          throw StateError('Cached result should avoid a network request');
        }),
      );
      await secondRepo.fetchRemote(
        field: RemoteField.callCenter,
        withinDays: 30,
        egyptOnly: false,
      );

      expect(networkRequests, 1);
      secondRepo.close();
    },
  );
}
