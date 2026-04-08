import 'dart:async';

import 'package:multicast_dns/multicast_dns.dart';

class MdnsEndpoint {
  const MdnsEndpoint({
    required this.instanceName,
    required this.hostName,
    required this.ipAddress,
    required this.port,
  });

  final String instanceName;
  final String hostName;
  final String ipAddress;
  final int port;
}

abstract class MdnsService {
  Future<MdnsEndpoint?> discoverVoxloopService({
    Duration timeout = const Duration(seconds: 5),
  });
}

/// mDNS discovery for `_voxloop._tcp.local`.
class RealMdnsService implements MdnsService {
  RealMdnsService({MDnsClient Function()? clientFactory})
    : _clientFactory = clientFactory ?? MDnsClient.new;

  static const String voxloopServiceName = '_voxloop._tcp.local';

  final MDnsClient Function() _clientFactory;

  @override
  Future<MdnsEndpoint?> discoverVoxloopService({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final client = _clientFactory();

    try {
      await client.start();

      final ptrRecord = await client
          .lookup<PtrResourceRecord>(
            ResourceRecordQuery.serverPointer(voxloopServiceName),
            timeout: timeout,
          )
          .first;
      final srvRecord = await client
          .lookup<SrvResourceRecord>(
            ResourceRecordQuery.service(ptrRecord.domainName),
            timeout: timeout,
          )
          .first;
      final addressRecord = await client
          .lookup<IPAddressResourceRecord>(
            ResourceRecordQuery.addressIPv4(srvRecord.target),
            timeout: timeout,
          )
          .first;

      return MdnsEndpoint(
        instanceName: ptrRecord.domainName,
        hostName: srvRecord.target,
        ipAddress: addressRecord.address.address,
        port: srvRecord.port,
      );
    } on TimeoutException {
      return null;
    } on StateError {
      return null;
    } finally {
      client.stop();
    }
  }
}
