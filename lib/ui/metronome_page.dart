import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:beat_master/providers/set_list_provider.dart';
import 'package:beat_master/models/song.dart';
import 'package:beat_master/models/set_list.dart';

class MetronomePage extends StatelessWidget {
  const MetronomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SetListProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text('Beat Master', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.library_music_outlined),
            tooltip: 'Set Lists',
            onPressed: () => _showSetListDrawer(context),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Song to Current Setlist',
            onPressed: () => _showAddSongDialog(context, provider.currentSetList),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildTempoDisplay(context, provider),
              const SizedBox(height: 24),
              _buildTempoSlider(context, provider),
              const SizedBox(height: 48),
              _buildMainControls(context, provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTempoDisplay(BuildContext context, SetListProvider provider) {
    return Column(
      children: [
        Text(
          provider.activeSong.name.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 16,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          provider.activeSong.tempo.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 120,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        Text(
          '${provider.activeSong.timeSignatureTop}/${provider.activeSong.timeSignatureBottom}',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildTempoSlider(BuildContext context, SetListProvider provider) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.remove, color: Colors.white, size: 32),
          onPressed: () => provider.updateTempo(provider.activeSong.tempo - 1),
        ),
        Expanded(
          child: Slider(
            value: provider.activeSong.tempo.toDouble(),
            min: 40,
            max: 300,
            activeColor: Colors.tealAccent,
            inactiveColor: Colors.grey.shade700,
            onChanged: (value) => provider.updateTempo(value.toInt()),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add, color: Colors.white, size: 32),
          onPressed: () => provider.updateTempo(provider.activeSong.tempo + 1),
        ),
      ],
    );
  }

  Widget _buildMainControls(BuildContext context, SetListProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        SizedBox(
          width: 120,
          height: 60,
          child: OutlinedButton(
            onPressed: provider.tapTempo,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white, side: const BorderSide(color: Colors.tealAccent),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('TAP', style: TextStyle(fontSize: 20)),
          ),
        ),
        SizedBox(
          width: 120,
          height: 120,
          child: FloatingActionButton(
            onPressed: provider.togglePlay,
            backgroundColor: Colors.tealAccent,
            child: Icon(
              provider.isPlaying ? Icons.pause : Icons.play_arrow,
              color: const Color(0xFF1E1E1E),
              size: 80,
            ),
          ),
        ),
      ],
    );
  }

  void _showSetListDrawer(BuildContext context) {
    final provider = Provider.of<SetListProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2C2C),
      builder: (_) {
        // Use a new context to get the provider
        return ChangeNotifierProvider.value(
          value: provider,
          child: Consumer<SetListProvider>(
            builder: (ctx, prov, child) {
              return Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.add, color: Colors.tealAccent),
                    title: const Text('New Set List', style: TextStyle(color: Colors.white)),
                    onTap: () async {
                      Navigator.pop(context);
                      final name = await _showTextInputDialog(ctx, 'New Set List Name');
                      if (name != null && name.isNotEmpty) {
                        prov.addSetList(name);
                      }
                    },
                  ),
                  const Divider(color: Colors.grey),
                  Expanded(
                    child: prov.setLists.isEmpty
                        ? const Center(child: Text('No set lists yet.', style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            itemCount: prov.setLists.length,
                            itemBuilder: (lctx, i) {
                              final setList = prov.setLists[i];
                              return ExpansionTile(
                                title: Text(setList.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                children: setList.songs.map((song) => ListTile(
                                  title: Text(song.name, style: const TextStyle(color: Colors.white70)),
                                  subtitle: Text('${song.tempo} BPM', style: const TextStyle(color: Colors.white54)),
                                  onTap: () {
                                    prov.selectSetList(setList);
                                    prov.selectSong(song);
                                    Navigator.pop(context);
                                  },
                                )).toList(),
                                onExpansionChanged: (isExpanding) {
                                  if (isExpanding) {
                                    prov.selectSetList(setList);
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _showAddSongDialog(BuildContext context, SetList? currentSetList) {
    if (currentSetList == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select a set list first!'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    final provider = Provider.of<SetListProvider>(context, listen: false);
    final nameController = TextEditingController();
    final tempoController = TextEditingController(text: provider.activeSong.tempo.toString());

    showDialog(
      context: context,
      builder: (dCtx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C2C),
          title: const Text('Add New Song', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Song Name', labelStyle: TextStyle(color: Colors.white70)),
              ),
              TextField(
                controller: tempoController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Tempo (BPM)', labelStyle: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
            TextButton(
              child: const Text('Add'),
              onPressed: () {
                final name = nameController.text;
                final tempo = int.tryParse(tempoController.text) ?? 120;
                if (name.isNotEmpty) {
                  provider.addSongToSetList(currentSetList, Song(name: name, tempo: tempo));
                  Navigator.pop(dCtx);
                }
              },
            ),
          ],
        );
      },
    );
  }
  
  Future<String?> _showTextInputDialog(BuildContext context, String title) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dCtx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.tealAccent)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(dCtx, controller.text),
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
