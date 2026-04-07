class UserSettings {
  final bool killSwitch;
  final bool autoConnect;
  final String selectedProtocol;
  final bool darkMode;
  final bool notifications;
  final bool saveDataLogs;
  final String? lastServerId;

  UserSettings({
    required this.killSwitch,
    required this.autoConnect,
    required this.selectedProtocol,
    required this.darkMode,
    required this.notifications,
    required this.saveDataLogs,
    this.lastServerId,
  });

  factory UserSettings.defaults() {
    return UserSettings(
      killSwitch: false,
      autoConnect: false,
      selectedProtocol: 'VMESS',
      darkMode: false,
      notifications: true,
      saveDataLogs: true,
      lastServerId: null,
    );
  }

  UserSettings copyWith({
    bool? killSwitch,
    bool? autoConnect,
    String? selectedProtocol,
    bool? darkMode,
    bool? notifications,
    bool? saveDataLogs,
    String? lastServerId,
  }) {
    return UserSettings(
      killSwitch: killSwitch ?? this.killSwitch,
      autoConnect: autoConnect ?? this.autoConnect,
      selectedProtocol: selectedProtocol ?? this.selectedProtocol,
      darkMode: darkMode ?? this.darkMode,
      notifications: notifications ?? this.notifications,
      saveDataLogs: saveDataLogs ?? this.saveDataLogs,
      lastServerId: lastServerId ?? this.lastServerId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'killSwitch': killSwitch,
      'autoConnect': autoConnect,
      'selectedProtocol': selectedProtocol,
      'darkMode': darkMode,
      'notifications': notifications,
      'saveDataLogs': saveDataLogs,
      'lastServerId': lastServerId,
    };
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      killSwitch: json['killSwitch'] ?? false,
      autoConnect: json['autoConnect'] ?? false,
      selectedProtocol: json['selectedProtocol'] ?? 'VMESS',
      darkMode: json['darkMode'] ?? false,
      notifications: json['notifications'] ?? true,
      saveDataLogs: json['saveDataLogs'] ?? true,
      lastServerId: json['lastServerId'],
    );
  }
}
