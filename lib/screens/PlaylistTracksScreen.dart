import 'package:flutter/material.dart';
import '../services/spotify_service.dart';
import '../components/TrackCard.dart';

// Tela que recebe um álbum/playlist como parâmetro e lista suas faixas
class PlaylistTracksScreen extends StatefulWidget {
  final Map<String, dynamic> playlist;

  const PlaylistTracksScreen({super.key, required this.playlist});

  @override
  State<PlaylistTracksScreen> createState() => _PlaylistTracksScreenState();
}

class _PlaylistTracksScreenState extends State<PlaylistTracksScreen> {
  final SpotifyService _service = SpotifyService();

  List<Map<String, dynamic>> _tracks = [];
  bool _isLoading = true;
  String? _error;

  String get _itemId => widget.playlist['id'] ?? '';
  String get _itemName => widget.playlist['name'] ?? 'Álbum';
  bool get _isAlbum => widget.playlist['type'] == 'album' || widget.playlist['album_type'] != null;

  String get _imageUrl {
    final images = widget.playlist['images'] as List<dynamic>? ?? [];
    return images.isNotEmpty ? images[0]['url'] : '';
  }

  @override
  void initState() {
    super.initState();
    _loadTracks();
  }

  Future<void> _loadTracks() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final tracks = _isAlbum
          ? await _service.getAlbumTracks(_itemId)
          : await _service.getPlaylistTracks(_itemId);
      setState(() {
        _tracks = tracks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erro ao carregar músicas.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF121212),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _itemName,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              background: _imageUrl.isNotEmpty
                  ? ShaderMask(
                      shaderCallback: (rect) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xFF121212)],
                      ).createShader(rect),
                      blendMode: BlendMode.darken,
                      child: Image.network(_imageUrl, fit: BoxFit.cover),
                    )
                  : Container(color: const Color(0xFF282828)),
            ),
          ),

          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: Color(0xFF43B6CC))),
            )
          else if (_error != null)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: _loadTracks, child: const Text('Tentar novamente')),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => TrackCard(track: _tracks[index]),
                  childCount: _tracks.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}