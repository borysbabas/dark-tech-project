import 'package:flutter/foundation.dart';

abstract class DeviceLink {
  ValueListenable<bool> get connected;
  Future<void> connect();
  Future<void> disconnect();
  Future<void> send(String command);
}

class FakeLink implements DeviceLink {
  final _connected = ValueNotifier<bool>(false);

  @override
  ValueListenable<bool> get connected => _connected;

  @override
  Future<void> connect() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _connected.value = true;
  }

  @override
  Future<void> disconnect() async => _connected.value = false;

  @override
  Future<void> send(String command) async {
    debugPrint('SEND -> "${command.trim()}"');
  }
}