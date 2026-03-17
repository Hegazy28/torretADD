import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:torret/core/tts_service.dart';

class TcpServer extends ChangeNotifier {
  ServerSocket? _server;
  Socket? _currentClient;
  TtsService ttsService = TtsService();

  final _messageController = StreamController<String>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  final _unityConnectionController = StreamController<bool>.broadcast();
  Stream<bool> get unityConnectionStream => _unityConnectionController.stream;
  bool isUnityConnected = false;

  // call this wherever connection is established/lost:
  void _setUnityConnected(bool value) {
    isUnityConnected = value;
    _unityConnectionController.add(value);
  }

  // Stream to listen to AI responses
  Stream<String> get aiResponseStream => _messageController.stream;

  // Stream to track connection state
  Stream<bool> get connectionStateStream => _connectionController.stream;

  // Current connection state
  bool get isConnected => _currentClient != null;

  // Function 1: Start server and return connection state
  Future<bool> startServer() async {
    try {
      _server = await ServerSocket.bind(InternetAddress.anyIPv4, 5000);
      print("SERVER STARTED ON PORT 5000");

      _server!.listen((client) {
        print("CLIENT CONNECTED");
        _setUnityConnected(
          true,
        ); // Mark Unity as connected when a client connects
        _currentClient = client;
        _connectionController.add(true); // Emit connected state

        _handleAIResponses(client);
      });

      return true; // Server started successfully
    } catch (e) {
      print("ERROR STARTING SERVER: $e");
      _connectionController.add(false);
      return false; // Server failed to start
    }
  }

  // Function 2: Handle AI response stream
  void _handleAIResponses(Socket client) {
    client.listen(
      (data) {
        String chunk = utf8.decode(data).trim();
        print("RECEIVED CHUNK: $chunk");
        _messageController.add(chunk);
        ttsService.speak(chunk); // Speak the received chunk
      },
      onError: (error) {
        print("ERROR RECEIVING DATA: $error");
        _messageController.addError(error);
        _handleDisconnection();
      },
      onDone: () {
        print("AI MODEL DISCONNECTED");
        _handleDisconnection();
        _setUnityConnected(
          false,
        ); // Mark Unity as disconnected when AI disconnects
      },
    );
  }

  // Handle disconnection
  void _handleDisconnection() {
    _currentClient = null;
    _connectionController.add(false); // Emit disconnected state
  }

  // Manually disconnect
  void disconnect() {
    _currentClient?.close();
    _handleDisconnection();
  }

  // Clean up
  @override
  void dispose() {
    super.dispose();
    _messageController.close();
    _connectionController.close();
    _server?.close();
  }
}
