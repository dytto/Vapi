import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TrackDetailScreen extends StatelessWidget {
  // Parâmetro passado via Navigator
  final Map<String, dynamic> track;

  const TrackDetailScreen({super.key, required this.track});

  String get _artistNames {
    final artists = track['artists'] as List<dynamic>? ?? [];
    return artists.map((a) => a['name']).join(', ');
  }

  String get _albumName {
    return track['album']?['name'] ?? 'Álbum desconhecido';
  }

  String get _imageUrl {
    final images = track['album']?['images'] as List<dynamic>? ?? [];
    return images.isNotEmpty ? images[0]['url'] : '';
  }

  String get _spotifyUrl {
    return track['external_urls']?['spotify'] ?? '';
  }

  String _formatDuration(int ms) {
    final duration = Duration(milliseconds: ms);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _openSpotify() async {
    final uri = Uri.parse(_spotifyUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Música'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Capa do álbum
            if (_imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  _imageUrl,
                  width: 260,
                  height: 260,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 260,
                    height: 260,
                    color: const Color(0xFF282828),
                    child: const Icon(Icons.album,
                        size: 80, color: Colors.grey),
                  ),
                ),
              ),

            const SizedBox(height: 32),

            // Nome da música
            Text(
              track['name'] ?? 'Sem nome',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Artistas
            Text(
              _artistNames,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF43B6CC),
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 24),

            // Informações do álbum
            _InfoRow(
              icon: Icons.album_rounded,
              label: 'Álbum',
              value: _albumName,
            ),

            const SizedBox(height: 12),

            // Duração
            if (track['duration_ms'] != null)
              _InfoRow(
                icon: Icons.timer_rounded,
                label: 'Duração',
                value: _formatDuration(track['duration_ms']),
              ),

            const SizedBox(height: 12),

            // Explicit
            _InfoRow(
              icon: Icons.explicit_rounded,
              label: 'Conteúdo explícito',
              value: (track['explicit'] == true) ? 'Sim' : 'Não',
            ),

            const SizedBox(height: 40),

            // Botão abrir no Spotify
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _spotifyUrl.isNotEmpty ? _openSpotify : null,
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text(
                  'Ouvir no Spotify',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Componente auxiliar de linha de informação — parâmetros próprios
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF282828),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF43B6CC), size: 22),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}