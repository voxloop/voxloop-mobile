import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

abstract class TcpTransport {
  Stream<void> get onDisconnected;

  Future<void> send(Uint8List bytes);
  Future<void> close();
}

abstract class TcpTransportFactory {
  Future<TcpTransport> connect({
    required String host,
    required int port,
    Duration timeout = const Duration(seconds: 5),
  });
}

class SocketTcpTransportFactory implements TcpTransportFactory {
  const SocketTcpTransportFactory();

  @override
  Future<TcpTransport> connect({
    required String host,
    required int port,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final socket = await Socket.connect(host, port, timeout: timeout);
    return SocketTcpTransport._(socket);
  }
}

class SocketTcpTransport implements TcpTransport {
  SocketTcpTransport._(Socket socket) : _socket = socket {
    _subscription = _socket.listen(
      (_) {},
      onDone: _emitDisconnect,
      onError: (_, _) => _emitDisconnect(),
      cancelOnError: true,
    );
  }

  final Socket _socket;
  final StreamController<void> _disconnectController =
      StreamController<void>.broadcast();
  late final StreamSubscription<List<int>> _subscription;
  bool _closed = false;
  bool _disconnectEmitted = false;

  @override
  Stream<void> get onDisconnected => _disconnectController.stream;

  @override
  Future<void> send(Uint8List bytes) async {
    if (_closed) {
      throw const SocketException('TCP transport is closed.');
    }

    _socket.add(bytes);
    await _socket.flush();
  }

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }

    _closed = true;
    await _subscription.cancel();
    await _socket.close();
    await _disconnectController.close();
  }

  void _emitDisconnect() {
    if (_closed || _disconnectEmitted) {
      return;
    }

    _disconnectEmitted = true;
    _disconnectController.add(null);
  }
}
