import 'dart:io';
import 'dart:typed_data';

abstract class UdpTransport {
  Future<void> send(Uint8List bytes);
  Future<void> close();
}

abstract class UdpTransportFactory {
  Future<UdpTransport> connect({required String host, required int port});
}

class SocketUdpTransportFactory implements UdpTransportFactory {
  const SocketUdpTransportFactory();

  @override
  Future<UdpTransport> connect({
    required String host,
    required int port,
  }) async {
    final resolvedHost = await _resolveHost(host);
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    return SocketUdpTransport._(socket: socket, host: resolvedHost, port: port);
  }

  Future<InternetAddress> _resolveHost(String host) async {
    final parsed = InternetAddress.tryParse(host);
    if (parsed != null) {
      return parsed;
    }

    final results = await InternetAddress.lookup(host);
    if (results.isEmpty) {
      throw const SocketException('UDP host could not be resolved.');
    }

    return results.first;
  }
}

class SocketUdpTransport implements UdpTransport {
  SocketUdpTransport._({
    required RawDatagramSocket socket,
    required InternetAddress host,
    required int port,
  }) : _socket = socket,
       _host = host,
       _port = port;

  final RawDatagramSocket _socket;
  final InternetAddress _host;
  final int _port;
  bool _closed = false;

  @override
  Future<void> send(Uint8List bytes) async {
    if (_closed) {
      throw const SocketException('UDP transport is closed.');
    }

    final sentBytes = _socket.send(bytes, _host, _port);
    if (sentBytes != bytes.length) {
      throw const SocketException('UDP payload could not be sent completely.');
    }
  }

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }

    _closed = true;
    _socket.close();
  }
}
