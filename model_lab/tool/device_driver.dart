// Host-only bounded smoke driver; the same controller methods as the UI.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:vm_service/vm_service_io.dart';

Future<void> main(List<String> args) async {
  if (args.length < 2) {
    stderr.writeln(
      'device_driver.dart ws://127.0.0.1:PORT/AUTH/ws '
      'status|prepare [--accept-license]|load|release|voices|'
      'select-translation ID|select-speech ID|translate ko-en|en-ko ID TEXT|synthesize ID TEXT',
    );
    exitCode = 2;
    return;
  }
  final uri = Uri.parse(args[0]);
  if (uri.scheme != 'ws' || !['127.0.0.1', 'localhost'].contains(uri.host)) {
    throw ArgumentError(
      'Only the local authenticated debug VM service is allowed',
    );
  }
  final vm = await vmServiceConnectUri(uri.toString());
  Timer? progress;
  try {
    final mainIsolate = (await vm.getVM()).isolates!.firstWhere(
      (i) => i.name == 'main',
    );
    final params = <String, String>{'action': args[1]};
    switch (args[1]) {
      case 'opt-load':
        params['model'] = args[2];
      case 'opt-run':
        params['experimentId'] = args[2];
        params['inputId'] = args[3];
      case 'select-translation':
      case 'select-speech':
      case 'voice':
        params['id'] = args[2];
      case 'prepare':
      case 'prepare-speech':
        params['acceptLicense'] = '${args.contains('--accept-license')}';
      case 'load':
        if (args.length > 2) params['direction'] = args[2];
      case 'translate':
        params.addAll({
          'direction': args[2],
          'inputId': args[3],
          'text': args[4],
        });
      case 'synthesize':
      case 'speak':
        params.addAll({'inputId': args[2], 'text': args[3]});
        if (args.length > 4) params['rate'] = args[4];
    }
    if (args[1] != 'status') {
      progress = Timer.periodic(const Duration(seconds: 10), (_) async {
        try {
          final value = await vm.callServiceExtension(
            'ext.traversation.modelLab',
            isolateId: mainIsolate.id,
            args: {'action': 'status'},
          );
          stdout.writeln(jsonEncode({'progress': value.json?['status']}));
        } catch (_) {
          /* Final request reports actual failure. */
        }
      });
    }
    var result = await vm.callServiceExtension(
      'ext.traversation.modelLab',
      isolateId: mainIsolate.id,
      args: params,
    );
    final watch = Stopwatch()..start();
    while (args[1] != 'status' && result.json?['busy'] == true) {
      if (watch.elapsed.inSeconds >
          (args[1].startsWith('prepare') ? 1200 : 180)) {
        throw StateError('Timed out; use Stop in the Lab');
      }
      await Future<void>.delayed(const Duration(seconds: 1));
      result = await vm.callServiceExtension(
        'ext.traversation.modelLab',
        isolateId: mainIsolate.id,
        args: {'action': 'status'},
      );
    }
    final payload = result.json;
    final row =
        payload?[args[1].startsWith('opt-')
            ? 'lastOptimizationResult'
            : 'lastResult'];
    if (const [
          'translate',
          'synthesize',
          'speak',
          'load',
          'voices',
          'opt-load',
          'opt-run',
        ].contains(args[1]) &&
        row is Map &&
        row['status'] != 'ok') {
      // Command acceptance is not inference success; cancellation stays unsuccessful.
      payload?['ok'] = false;
    }
    stdout.writeln(jsonEncode(payload));
    if (payload?['ok'] != true) exitCode = 1;
  } finally {
    progress?.cancel();
    await vm.dispose();
  }
}
