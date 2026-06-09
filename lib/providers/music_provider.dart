import "package:flutter/material.dart";
import "../services/spotify_service.dart";

class MusicProvider extends ChangeNotifier {
  final SpotifyService _service = SpotifyService();

  List<Map<String, dynamic>> featuredPlaylists = [];
  bool isLoadingHome = false;
  String? homeError;

  List<Map<String, dynamic>> searchResults = [];
  bool isLoadingSearch = false;
  String? searchError;

  Future<void> loadFeaturedPlaylists() async {
    isLoadingHome = true;
    homeError = null;
    notifyListeners();

    try {
      featuredPlaylists = await _service.getFeaturedPlaylists();
    } catch (e, stack) {
      // Mostra o erro real no console para debug
      debugPrint("ERRO loadFeaturedPlaylists: $e");
      debugPrint("$stack");
      homeError = "Erro ao carregar playlists!";
    } finally {
      isLoadingHome = false;
      notifyListeners();
    }
  }

  Future<void> searchTracks(String query) async {
    if (query.trim().isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }

    isLoadingSearch = true;
    searchError = null;
    notifyListeners();

    try {
      searchResults = await _service.search(query);
    } catch (e, stack) {
      // Mostra o erro real no console para debug
      debugPrint("ERRO searchTracks: $e");
      debugPrint("$stack");
      // Exibe a mensagem de erro real na tela em vez de uma genérica
      searchError = "Erro: $e";
    } finally {
      isLoadingSearch = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    searchResults = [];
    searchError = null;
    notifyListeners();
  }
}