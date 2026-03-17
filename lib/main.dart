import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:torret/constants/app_colors.dart';
import 'package:torret/constants/app_fonts.dart';
import 'package:torret/core/stt_service.dart';
import 'package:torret/core/tcp.dart';
import 'package:torret/core/tts_service.dart';
import 'package:torret/ui/home.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TtsService()),
        ChangeNotifierProvider(create: (_) => TcpServer()),
        ChangeNotifierProvider(create: (_) => SttService()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SafeArea(
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: AppColors.surface,
              title: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text("Terminal", style: AppFonts.header),
                    Expanded(
                      child: ListTile(
                        title: Text("System V 4.0.2", style: AppFonts.title),
                        subtitle: Text(
                          "Weapon Voice Cmd",
                          style: AppFonts.body,
                        ),
                      ),
                    ),
                    // Image.asset(AppAssets.lacoste, height: 40, width: 40),
                    //Image.asset(AppAssets.logo, height: 52, width: 52),
                  ],
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("ENCRYPTION", style: AppFonts.status),
                          SizedBox(width: 20),
                          Text("SYNC STATUS", style: AppFonts.status),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("AES-256-HUD", style: AppFonts.status),
                          SizedBox(width: 20),
                          Text("LIVE", style: AppFonts.status),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: Home(),
          ),
        ),
      ),
    );
  }
}
