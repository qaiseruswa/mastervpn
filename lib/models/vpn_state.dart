import 'package:kingvpn/models/server.dart';

enum ConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

class VPNState {
  final ConnectionState connectionState;
  final VPNServer? connectedServer;
  final String? errorMessage;
  final int dataSent;
  final int dataReceived;
  final int connectionDuration;

  VPNState({
    required this.connectionState,
    this.connectedServer,
    this.errorMessage,
    this.dataSent = 0,
    this.dataReceived = 0,
    this.connectionDuration = 0,
  });

  bool get isConnected => connectionState == ConnectionState.connected;
  bool get isConnecting => connectionState == ConnectionState.connecting;
  bool get isDisconnected => connectionState == ConnectionState.disconnected;
  bool get hasError => connectionState == ConnectionState.error;

  String get formattedDuration {
    final hours = connectionDuration ~/ 3600;
    final minutes = (connectionDuration % 3600) ~/ 60;
    final seconds = connectionDuration % 60;

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedDataUsage {
    final totalMB = (dataSent + dataReceived) / (1024 * 1024);
    if (totalMB > 1024) {
      return '${(totalMB / 1024).toStringAsFixed(1)} GB';
    }
    return '${totalMB.toStringAsFixed(1)} MB';
  }

  String get formattedDataSent {
    final mb = dataSent / (1024 * 1024);
    if (mb > 1024) {
      return '${(mb / 1024).toStringAsFixed(1)} GB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }

  String get formattedDataReceived {
    final mb = dataReceived / (1024 * 1024);
    if (mb > 1024) {
      return '${(mb / 1024).toStringAsFixed(1)} GB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }

  VPNState copyWith({
    ConnectionState? connectionState,
    VPNServer? connectedServer,
    String? errorMessage,
    int? dataSent,
    int? dataReceived,
    int? connectionDuration,
  }) {
    return VPNState(
      connectionState: connectionState ?? this.connectionState,
      connectedServer: connectedServer ?? this.connectedServer,
      errorMessage: errorMessage ?? this.errorMessage,
      dataSent: dataSent ?? this.dataSent,
      dataReceived: dataReceived ?? this.dataReceived,
      connectionDuration: connectionDuration ?? this.connectionDuration,
    );
  }
}
