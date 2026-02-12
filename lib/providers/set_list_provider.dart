import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beat_master/models/set_list.dart';
import 'package:beat_master/models/song.dart';
import 'package:beat_master/services/metronome_service.dart';

class SetListProvider with ChangeNotifier {
  final MetronomeService _metronomeService;

  List<SetList> _setLists = [];
  SetList? _currentSetList;
  Song _activeSong = const Song(name: 'Default');
  
  final List<int> _tapTempoIntervals = [];
  static const int _maxTempo = 300;
  static const int _minTempo = 40;

  // Public getters
  List<SetList> get setLists => _setLists;
  SetList? get currentSetList => _currentSetList;
  Song get activeSong => _activeSong;
  bool get isPlaying => _metronomeService.isPlaying;

  SetListProvider(this._metronomeService) {
    _loadSetListsFromPrefs();
  }

  Future<void> initialize() async {
    await _metronomeService.init();
    notifyListeners();
  }

  void togglePlay() {
    if (isPlaying) {
      _metronomeService.stop();
    } else {
      _metronomeService.start(
        tempo: _activeSong.tempo,
        timeSignatureTop: _activeSong.timeSignatureTop,
      );
    }
    notifyListeners();
  }

  void updateTempo(int newTempo) {
    if (newTempo < _minTempo || newTempo > _maxTempo) return;

    _activeSong = _activeSong.copyWith(tempo: newTempo);
    _restartMetronomeIfPlaying();
    notifyListeners();
  }
  
  void tapTempo() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_tapTempoIntervals.isNotEmpty) {
      final lastTap = _tapTempoIntervals.last;
      final interval = now - lastTap;
      
      // Reset if tap is too slow (more than 2 seconds)
      if (interval > 2000) {
        _tapTempoIntervals.clear();
      }
    }
    
    _tapTempoIntervals.add(now);
    if (_tapTempoIntervals.length > 2) {
      // Calculate average of last few taps
      final relevantTaps = _tapTempoIntervals.length > 5 ? _tapTempoIntervals.sublist(_tapTempoIntervals.length - 5) : _tapTempoIntervals;
      final intervals = List.generate(relevantTaps.length - 1, (i) => relevantTaps[i+1] - relevantTaps[i]);
      final averageInterval = intervals.reduce((a, b) => a + b) / intervals.length;
      
      if (averageInterval > 0) {
        final newTempo = (60000 / averageInterval).round().clamp(_minTempo, _maxTempo);
        updateTempo(newTempo);
      }
    }
     notifyListeners();
  }


  void addSetList(String name) {
    _setLists.add(SetList(name: name));
    _saveSetListsToPrefs();
    notifyListeners();
  }

  void addSongToSetList(SetList setList, Song song) {
    setList.songs.add(song);
    _saveSetListsToPrefs();
    notifyListeners();
  }

  void selectSetList(SetList setList) {
    _currentSetList = setList;
    if (setList.songs.isNotEmpty) {
      _activeSong = setList.songs.first;
    } else {
      // Reset to a default song if the setlist is empty
      _activeSong = const Song(name: 'Default');
    }
    _restartMetronomeIfPlaying();
    notifyListeners();
  }

  void selectSong(Song song) {
    _activeSong = song;
    _restartMetronomeIfPlaying();
    notifyListeners();
  }

  void _restartMetronomeIfPlaying() {
    if (isPlaying) {
      _metronomeService.stop();
      _metronomeService.start(
        tempo: _activeSong.tempo,
        timeSignatureTop: _activeSong.timeSignatureTop,
      );
    }
  }

  // --- Persistence ---

  Future<void> _saveSetListsToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(_setLists.map((sl) => sl.toJson()).toList());
    await prefs.setString('setLists', encodedData);
  }

  Future<void> _loadSetListsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedData = prefs.getString('setLists');
    if (encodedData != null) {
      final List<dynamic> decodedData = jsonDecode(encodedData);
      _setLists = decodedData.map((item) => SetList.fromJson(item)).toList();
      if (_setLists.isNotEmpty) {
        _currentSetList = _setLists.first;
        if (_currentSetList!.songs.isNotEmpty) {
          _activeSong = _currentSetList!.songs.first;
        }
      }
    }
    notifyListeners();
  }
  
  Future<String?> exportSetList(SetList setList) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final sanitizedName = setList.name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      final file = File('${directory.path}/$sanitizedName.json');
      final json = jsonEncode(setList.toJson());
      await file.writeAsString(json);
      return file.path;
    } catch (e) {
      debugPrint('Error exporting setlist: $e');
      return null;
    }
  }

  Future<SetList?> importSetList(File file) async {
    try {
      final jsonString = await file.readAsString();
      final setList = SetList.fromJson(jsonDecode(jsonString));
      _setLists.add(setList);
      await _saveSetListsToPrefs();
      notifyListeners();
      return setList;
    } catch (e) {
      debugPrint('Error importing setlist: $e');
      return null;
    }
  }

  @override
  void dispose() {
    _metronomeService.dispose();
    super.dispose();
  }
}
