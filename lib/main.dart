import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:file_picker/file_picker.dart';

void main() => runApp(const AshtreeApp());

class AshtreeApp extends StatelessWidget {
  const AshtreeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ashtree',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E0E10),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF2E93),
          secondary: Color(0xFFFF5CA8),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF141418),
          selectedItemColor: Color(0xFFFF2E93),
          unselectedItemColor: Colors.grey,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class Track {
  final String title;
  final String path;
  final bool isLocal;
  Track({required this.title, required this.path, this.isLocal = true});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _player = AudioPlayer();
  final List<Track> _tracks = [];
  String _searchQuery = '';
  int _tabIndex = 0;
  Track? _currentTrack;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (mounted) setState(() => _isPlaying = state.playing);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _uploadSong() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'flac', 'm4a', 'aac'],
    );
    if (result != null && result.files.single.path != null) {
      final file = result.files.single;
      setState(() {
        _tracks.add(Track(title: file.name, path: file.path!, isLocal: true));
      });
    }
  }

  Future<void> _playTrack(Track track) async {
    try {
      setState(() => _currentTrack = track);
      await _player.setFilePath(track.path);
      await _player.play();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error playing track: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTracks = _tracks
        .where((t) => t.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.park, color: Color(0xFFFF2E93), size: 28),
            SizedBox(width: 8),
            Text('Ashtree', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _uploadSong,
            icon: const Icon(Icons.upload_file, color: Color(0xFFFF5CA8)),
            tooltip: 'Upload Song',
          ),
        ],
      ),
      body: Column(
        children: [
          if (_tabIndex == 1)
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search your uploaded songs...',
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFFF5CA8)),
                  filled: true,
                  fillColor: const Color(0xFF1C1C22),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          Expanded(
            child: _tabIndex == 2
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Online Tab\n\nYahan aap Google Sign-In + authorized audio stream URLs connect kar sakte hain.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                : filteredTracks.isEmpty
                    ? Center(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF2E93),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _uploadSong,
                          icon: const Icon(Icons.add),
                          label: const Text('Apna Pehla Song Upload Karein'),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredTracks.length,
                        itemBuilder: (context, index) {
                          final track = filteredTracks[index];
                          final isCurrent = _currentTrack?.path == track.path;
                          return ListTile(
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFF261822),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.music_note,
                                  color: Color(0xFFFF2E93)),
                            ),
                            title: Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isCurrent
                                    ? const Color(0xFFFF5CA8)
                                    : Colors.white,
                              ),
                            ),
                            subtitle: const Text('Local • High Quality',
                                style: TextStyle(color: Colors.grey)),
                            onTap: () => _playTrack(track),
                          );
                        },
                      ),
          ),
          if (_currentTrack != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFF1F1620),
                border: Border(top: BorderSide(color: Color(0xFFFF2E93))),
              ),
              child: Row(
                children: [
                  const Icon(Icons.park, color: Color(0xFFFF2E93)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _currentTrack!.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _isPlaying ? Icons.pause_circle : Icons.play_circle,
                      color: const Color(0xFFFF2E93),
                      size: 32,
                    ),
                    onPressed: () {
                      _isPlaying ? _player.pause() : _player.play();
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.cloud), label: 'Online'),
        ],
      ),
    );
  }
}
