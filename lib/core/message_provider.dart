import 'package:flutter/material.dart';
import 'package:torret/core/tcp.dart';

class MessageProvider extends ChangeNotifier {
  TcpServer tcp = TcpServer();

  void unityState() {
    tcp.connectionStateStream.listen((isConnected) {
      if (isConnected) {
        print("✅ Connected to AI model");
      } else {
        print("❌ Disconnected from AI model");
      }
    });
  }

  void aiResponse() {
    tcp.aiResponseStream.listen((chunk) {
      print("AI says: $chunk");
    });
  }
}
