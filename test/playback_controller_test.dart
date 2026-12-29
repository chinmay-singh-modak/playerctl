import 'package:flutter_test/flutter_test.dart';
import 'package:playerctl/services/command_executor.dart';
import 'package:playerctl/services/playback_controller.dart';

class _FakeExecutor extends PlayerctlCommandExecutor {
  List<String>? lastArgs;
  String? output;

  @override
  Future<bool> executeCommandWithArgs(List<String> args) async {
    lastArgs = args;
    return true;
  }

  @override
  Future<String?> executeCommandWithOutput(
    String command, [
    String? player,
  ]) async => output;
}

void main() {
  late _FakeExecutor executor;
  late PlaybackController controller;

  setUp(() {
    executor = _FakeExecutor();
    controller = PlaybackController(executor);
  });

  test('seekTo converts microseconds to seconds', () async {
    await controller.seekTo(30500000);
    expect(executor.lastArgs, ['position', '30.500000']);
  });

  test('seekTo passes the selected player', () async {
    await controller.seekTo(30000000, 'spotify');
    expect(executor.lastArgs, ['--player=spotify', 'position', '30.000000']);
  });

  test('seek uses a direction suffix', () async {
    await controller.seek(10000000);
    expect(executor.lastArgs, ['position', '10.000000+']);

    await controller.seek(-10000000);
    expect(executor.lastArgs, ['position', '10.000000-']);
  });

  test('seekForward and seekBackward take seconds', () async {
    await controller.seekForward(10);
    expect(executor.lastArgs, ['position', '10.000000+']);

    await controller.seekBackward(5, 'spotify');
    expect(executor.lastArgs, ['--player=spotify', 'position', '5.000000-']);
  });

  test('getPosition converts fractional seconds to microseconds', () async {
    executor.output = '107.770000';
    expect(await controller.getPosition(), 107770000);
  });

  test('getPosition returns null when there is no valid output', () async {
    expect(await controller.getPosition(), isNull);

    executor.output = 'invalid';
    expect(await controller.getPosition(), isNull);
  });
}
