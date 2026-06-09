import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import "package:vapi/VapiApp.dart";
import "package:vapi/providers/music_provider.dart";

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => MusicProvider(),
      child: const VapiApp(),
    )
  );
}