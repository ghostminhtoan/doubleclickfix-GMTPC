class MouseConfig {
  const MouseConfig({
    this.leftMs = 60,
    this.rightMs = 60,
    this.middleMs = 50,
    this.ignoreInjected = true,
    this.startMinimized = false,
  });

  final int leftMs;
  final int rightMs;
  final int middleMs;
  final bool ignoreInjected;
  final bool startMinimized;

  MouseConfig copyWith({
    int? leftMs,
    int? rightMs,
    int? middleMs,
    bool? ignoreInjected,
    bool? startMinimized,
  }) {
    return MouseConfig(
      leftMs: leftMs ?? this.leftMs,
      rightMs: rightMs ?? this.rightMs,
      middleMs: middleMs ?? this.middleMs,
      ignoreInjected: ignoreInjected ?? this.ignoreInjected,
      startMinimized: startMinimized ?? this.startMinimized,
    );
  }

  Map<String, dynamic> toJson() => {
        'leftMs': leftMs,
        'rightMs': rightMs,
        'middleMs': middleMs,
        'ignoreInjected': ignoreInjected,
        'startMinimized': startMinimized,
      };

  factory MouseConfig.fromJson(Map<String, dynamic> json) {
    return MouseConfig(
      leftMs: (json['leftMs'] as num?)?.toInt().clamp(0, 200) ?? 60,
      rightMs: (json['rightMs'] as num?)?.toInt().clamp(0, 200) ?? 60,
      middleMs: (json['middleMs'] as num?)?.toInt().clamp(0, 200) ?? 50,
      ignoreInjected: json['ignoreInjected'] as bool? ?? true,
      startMinimized: json['startMinimized'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MouseConfig &&
        other.leftMs == leftMs &&
        other.rightMs == rightMs &&
        other.middleMs == middleMs &&
        other.ignoreInjected == ignoreInjected &&
        other.startMinimized == startMinimized;
  }

  @override
  int get hashCode => Object.hash(
        leftMs,
        rightMs,
        middleMs,
        ignoreInjected,
        startMinimized,
      );
}
