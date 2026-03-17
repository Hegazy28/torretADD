import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:siri_wave/siri_wave.dart';
import 'package:torret/constCombo/badge.dart';
import 'package:torret/constCombo/military_background_widget.dart';
import 'package:torret/constCombo/text_wave.dart';
import 'package:torret/constCombo/waves.dart';
import 'package:torret/core/stt_service.dart';
import 'package:torret/core/tcp.dart';
import 'package:torret/core/tts_service.dart';

enum DisplayMode { waveOnly, textOnly }

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  TcpServer server = TcpServer();
  DisplayMode _displayMode = DisplayMode.waveOnly;
  String _lastText = '';
  bool _micPermissionGranted = false;

  Future<bool> _requestMicPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> _initStt() async {
    final stt = context.read<SttService>();
    final granted = await _requestMicPermission();
    if (!mounted) return;

    setState(() {
      _micPermissionGranted = granted;
    });
    if (!granted) {
      return;
    }

    await stt.initialize();
    await stt.startListening();
  }

  @override
  void initState() {
    super.initState();
    server.startServer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initStt();
    });
  }

  @override
  void dispose() {
    server.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = context.watch<TtsService>().isPlaying;
    final stt = context.watch<SttService>();

    return Stack(
      fit: StackFit.expand,
      children: [
        MilitaryBackgroundWidget(),
        SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              StreamBuilder<bool>(
                stream: server.unityConnectionStream,
                initialData: server.isUnityConnected,
                builder: (context, snapshot) {
                  final connected = snapshot.data ?? false;
                  return SizedBox(
                    width: 280,
                    child: ConnectionBadge(
                      unityConnected: connected,
                      aiConnected: connected,
                    ),
                  );
                },
              ),
              StreamBuilder<String>(
                stream: server.aiResponseStream,
                builder: (context, snapshot) {
                  if (snapshot.hasData &&
                      snapshot.data != null &&
                      _lastText != snapshot.data) {
                    _lastText = snapshot.data!;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      context.read<TtsService>().speak(snapshot.data!);
                    });
                  }

                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: _displayMode == DisplayMode.waveOnly
                        ? SiriWaveWidget(
                            key: const ValueKey('wave'),
                            style: SiriWaveformStyle.ios_7,
                            amplitude: isPlaying ? 1.0 : 0,
                            speed: 0.1,
                            frequency: 6.0,
                            color: Colors.green,
                            backgroundColor: Colors.transparent,
                            width: 756.0,
                            height: 300,
                          )
                        : Padding(
                            key: const ValueKey('text'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 100,
                              vertical: 50,
                            ),
                            child: TextWave(
                              text: isPlaying ? _lastText : 'Waiting...',
                              fontSize: 40,
                              color: Colors.greenAccent,
                              speed: const Duration(milliseconds: 40),
                              pulse: false,
                            ),
                          ),
                  );
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildToggleButton(
                    icon: Icons.graphic_eq_outlined,
                    label: 'WAVE',
                    selected: _displayMode == DisplayMode.waveOnly,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _displayMode = DisplayMode.waveOnly);
                    },
                  ),
                  const SizedBox(width: 12),
                  _buildToggleButton(
                    icon: Icons.text_fields_outlined,
                    label: 'TEXT',
                    selected: _displayMode == DisplayMode.textOnly,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _displayMode = DisplayMode.textOnly);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _micPermissionGranted
                    ? 'Listening automatically...'
                    : 'Microphone permission required. Please allow mic access.',
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Speech recognition:',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        )),
                    const SizedBox(height: 6),
                    Text(
                      stt.partialWords.isNotEmpty
                          ? stt.partialWords
                          : (stt.lastWords.isNotEmpty
                              ? stt.lastWords
                              : 'No speech recognized yet'),
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'monospace',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (stt.lastError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          'Error: ${stt.lastError!.errorMsg}',
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToggleButton({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? Colors.greenAccent.withOpacity(0.15)
              : Colors.transparent,
          border: Border.all(
            color: selected ? Colors.greenAccent : Colors.grey.withOpacity(0.4),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? Colors.greenAccent : Colors.grey,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.greenAccent : Colors.grey,
                fontSize: 12,
                fontFamily: 'monospace',
                letterSpacing: 2.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
