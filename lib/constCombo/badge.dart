import 'package:flutter/material.dart';

class ConnectionBadge extends StatefulWidget {
  final bool unityConnected;
  final bool aiConnected;

  const ConnectionBadge({
    Key? key,
    required this.unityConnected,
    required this.aiConnected,
  }) : super(key: key);

  @override
  State<ConnectionBadge> createState() => _ConnectionBadgeState();
}

class _ConnectionBadgeState extends State<ConnectionBadge>
    with TickerProviderStateMixin {
  bool _expanded = false;

  late AnimationController _expandController;
  late AnimationController _pulseController;
  late Animation<double> _expandAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOut,
    );
    _pulseAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _expandController.forward();
    } else {
      _expandController.reverse();
    }
  }

  bool get _allConnected => widget.unityConnected && widget.aiConnected;
  bool get _noneConnected => !widget.unityConnected && !widget.aiConnected;

  Color get _overallColor {
    if (_allConnected) return const Color(0xFF00FF88);
    if (_noneConnected) return const Color(0xFFFF3B3B);
    return const Color(0xFFFFB800);
  }

  String get _overallStatus {
    if (_allConnected) return 'ONLINE';
    if (_noneConnected) return 'OFFLINE';
    return 'PARTIAL';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: Listenable.merge([_expandAnimation, _pulseAnimation]),
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.75),
              border: Border.all(
                color: _overallColor.withOpacity(0.5),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: _overallColor.withOpacity(0.15),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Collapsed header ──────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Pulsing dot
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _overallColor.withOpacity(
                              _pulseAnimation.value,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _overallColor.withOpacity(0.6),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _overallStatus,
                          style: TextStyle(
                            color: _overallColor,
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: _overallColor.withOpacity(0.6),
                          size: 14,
                        ),
                      ],
                    ),
                  ),

                  // ── Expanded detail panel ─────────────────────────
                  SizeTransition(
                    sizeFactor: _expandAnimation,
                    axisAlignment: -1,
                    child: Column(
                      children: [
                        Container(
                          height: 1,
                          color: _overallColor.withOpacity(0.2),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildConnectionRow(
                                label: 'UNITY',
                                icon: Icons.videogame_asset_outlined,
                                connected: widget.unityConnected,
                              ),
                              const SizedBox(height: 8),
                              _buildConnectionRow(
                                label: 'AI MODEL',
                                icon: Icons.memory_outlined,
                                connected: widget.aiConnected,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildConnectionRow({
    required String label,
    required IconData icon,
    required bool connected,
  }) {
    final color = connected ? const Color(0xFF00FF88) : const Color(0xFFFF3B3B);
    final status = connected ? 'CONNECTED' : 'DISCONNECTED';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color.withOpacity(0.8), size: 13),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 9,
            fontFamily: 'monospace',
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(
          status,
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}
