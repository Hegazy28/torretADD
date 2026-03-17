import 'package:flutter/material.dart';
import 'package:siri_wave/siri_wave.dart';

class SiriWaveWidget extends StatefulWidget {
  final SiriWaveformStyle style;
  final double amplitude;
  final double speed;
  final double frequency; // For iOS 7 style
  final Color color; // For iOS 7 style
  final Color color1; // For iOS 9 style
  final Color color2; // For iOS 9 style
  final Color color3; // For iOS 9 style
  final Color backgroundColor;
  final double width;
  final double height;
  final bool showSupportBar; // For iOS 9 style

  const SiriWaveWidget({
    Key? key,
    this.style = SiriWaveformStyle.ios_9,
    this.amplitude = 1.0,
    this.speed = 0.2,
    this.frequency = 6.0,
    this.color = Colors.white,
    this.color1 = const Color(0xFFAD394C),
    this.color2 = const Color(0xFF30DC9B),
    this.color3 = const Color(0xFF0F52A9),
    this.backgroundColor = Colors.black,
    this.width = 360.0,
    this.height = 180.0,
    this.showSupportBar = true,
  }) : super(key: key);

  @override
  State<SiriWaveWidget> createState() => _SiriWaveWidgetState();
}

class _SiriWaveWidgetState extends State<SiriWaveWidget> {
  late SiriWaveformController controller;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    if (widget.style == SiriWaveformStyle.ios_7) {
      controller = IOS7SiriWaveformController(
        amplitude: widget.amplitude,
        speed: widget.speed,
        frequency: widget.frequency.round(),
        color: widget.color,
      );
    } else {
      controller = IOS9SiriWaveformController(
        amplitude: widget.amplitude,
        speed: widget.speed,
        color1: widget.color1,
        color2: widget.color2,
        color3: widget.color3,
      );
    }
  }

  @override
  void didUpdateWidget(SiriWaveWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style) {
      _initializeController();
    } else {
      controller.amplitude = widget.amplitude;
      controller.speed = widget.speed;

      if (widget.style == SiriWaveformStyle.ios_7) {
        (controller as IOS7SiriWaveformController).frequency = widget.frequency
            .round();
        (controller as IOS7SiriWaveformController).color = widget.color;
      } else {
        (controller as IOS9SiriWaveformController).color1 = widget.color1;
        (controller as IOS9SiriWaveformController).color2 = widget.color2;
        (controller as IOS9SiriWaveformController).color3 = widget.color3;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      color: widget.backgroundColor,
      child: widget.style == SiriWaveformStyle.ios_7
          ? SiriWaveform.ios7(
              controller: controller as IOS7SiriWaveformController,
              options: IOS7SiriWaveformOptions(
                height: widget.height,
                width: widget.width,
              ),
            )
          : SiriWaveform.ios9(
              controller: controller as IOS9SiriWaveformController,
              options: IOS9SiriWaveformOptions(
                height: widget.height,
                width: widget.width,
                showSupportBar: widget.showSupportBar,
              ),
            ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
