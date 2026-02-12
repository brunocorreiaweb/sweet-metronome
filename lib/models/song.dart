import 'package:flutter/foundation.dart';

@immutable
class Song {
  final String name;
  final int tempo;
  final int timeSignatureTop;
  final int timeSignatureBottom;
  final int subdivisions;

  const Song({
    required this.name,
    this.tempo = 120,
    this.timeSignatureTop = 4,
    this.timeSignatureBottom = 4,
    this.subdivisions = 1,
  });

  Song copyWith({
    String? name,
    int? tempo,
    int? timeSignatureTop,
    int? timeSignatureBottom,
    int? subdivisions,
  }) {
    return Song(
      name: name ?? this.name,
      tempo: tempo ?? this.tempo,
      timeSignatureTop: timeSignatureTop ?? this.timeSignatureTop,
      timeSignatureBottom: timeSignatureBottom ?? this.timeSignatureBottom,
      subdivisions: subdivisions ?? this.subdivisions,
    );
  }

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      name: json['name'] as String,
      tempo: json['tempo'] as int,
      timeSignatureTop: json['timeSignatureTop'] as int,
      timeSignatureBottom: json['timeSignatureBottom'] as int,
      subdivisions: json['subdivisions'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'tempo': tempo,
      'timeSignatureTop': timeSignatureTop,
      'timeSignatureBottom': timeSignatureBottom,
      'subdivisions': subdivisions,
    };
  }
}
