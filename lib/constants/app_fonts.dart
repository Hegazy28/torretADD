import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFonts {
  // =============================
  // TITLES
  // =============================
  static final TextStyle title = GoogleFonts.orbitron(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.4,
    color: Colors.white,
  );

  static final TextStyle header = GoogleFonts.orbitron(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: Colors.white,
  );

  // =============================
  // MAIN COMMAND TEXT
  // =============================
  static final TextStyle command = GoogleFonts.jetBrainsMono(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.1,
    color: Colors.greenAccent,
  );

  // =============================
  // BODY TEXT
  // =============================
  static final TextStyle body = GoogleFonts.inter(
    fontSize: 14,
    color: Colors.white70,
  );

  // =============================
  // STATUS TEXT
  // =============================
  static final TextStyle status = GoogleFonts.jetBrainsMono(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: Colors.greenAccent,
  );

  // =============================
  // BUTTON TEXT
  // =============================
  static final TextStyle button = GoogleFonts.orbitron(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.1,
    color: Colors.black,
  );

  // =============================
  // LOG TEXT
  // =============================
  static final TextStyle log = GoogleFonts.jetBrainsMono(
    fontSize: 12,
    color: Colors.greenAccent,
  );
}
