import 'package:beat_master/models/song.dart';

class SetList {
  String name;
  List<Song> songs;

  SetList({
    required this.name,
    List<Song>? songs,
  }) : songs = songs ?? [];

  factory SetList.fromJson(Map<String, dynamic> json) {
    var songList = json['songs'] as List;
    List<Song> songs = songList.map((i) => Song.fromJson(i)).toList();
    return SetList(
      name: json['name'],
      songs: songs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'songs': songs.map((s) => s.toJson()).toList(),
    };
  }
}
