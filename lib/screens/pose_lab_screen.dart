import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/avatar_controller.dart';
import '../widgets/avatar_stage.dart';
import '../widgets/axis_slider.dart';
import '../widgets/bone_picker.dart';
import '../widgets/pressable_label.dart';
import '../widgets/status_line.dart';
import '../widgets/top_bar.dart';

class PoseLabScreen extends StatefulWidget {
  const PoseLabScreen({super.key});

  @override
  State<PoseLabScreen> createState() => _PoseLabScreenState();
}

class _PoseLabScreenState extends State<PoseLabScreen> {
  static const _parts = [
    'Shoulder',
    'UpperArm',
    'LowerArm',
    'Hand',
    'ThumbMetacarpal',
    'ThumbProximal',
    'ThumbDistal',
    'IndexProximal',
    'IndexIntermediate',
    'IndexDistal',
    'MiddleProximal',
    'MiddleIntermediate',
    'MiddleDistal',
    'RingProximal',
    'RingIntermediate',
    'RingDistal',
    'LittleProximal',
    'LittleIntermediate',
    'LittleDistal',
  ];

  static Map<String, List<double>> _freshAngles() => {
    'leftUpperArm': [0.0, 0.0, -66.0],
    'rightUpperArm': [0.0, 0.0, 66.0],
  };

  final AvatarController _avatar = AvatarController();
  final List<Map<String, dynamic>> _frames = [];
  Map<String, List<double>> _angles = _freshAngles();
  String _side = 'right';
  String _part = 'UpperArm';
  double _gap = 600;
  bool _zoomed = false;
  String? _note;

  String get _bone => '$_side$_part';
  List<double> get _current =>
      _angles.putIfAbsent(_bone, () => [0.0, 0.0, 0.0]);

  @override
  void initState() {
    super.initState();
    _avatar.onSignDone = _restoreLabPose;
  }

  Map<String, dynamic> _poseJson() => {
    for (final e in _angles.entries)
      e.key: e.value.map((v) => v.round()).toList(),
  };

  void _flash(String message) {
    setState(() => _note = message);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _note = null);
    });
  }

  void _setAxis(int index, double value) {
    setState(() => _current[index] = value);
    final a = _current;
    _avatar.setBone(_bone, a[0], a[1], a[2]);
  }

  void _restoreLabPose() {
    for (final e in _angles.entries) {
      _avatar.setBone(e.key, e.value[0], e.value[1], e.value[2]);
    }
  }

  void _reset() {
    _avatar.resetPose();
    setState(() => _angles = _freshAngles());
  }

  void _toggleZoom() {
    setState(() => _zoomed = !_zoomed);
    _avatar.setZoom(_zoomed ? 0.55 : 1.0);
  }

  void _addFrame() {
    final ms = _frames.isEmpty ? 0 : (_frames.last['ms'] as int) + _gap.round();
    setState(() => _frames.add({'ms': ms, 'pose': _poseJson()}));
    _flash('FRAME ${_frames.length} ADDED');
  }

  void _undo() {
    if (_frames.isEmpty) return;
    setState(() => _frames.removeLast());
  }

  void _clear() => setState(_frames.clear);

  void _play() {
    if (_frames.length < 2) {
      _flash('ADD AT LEAST TWO FRAMES');
      return;
    }
    _avatar.playSign({'frames': _frames});
  }

  Future<void> _copy() async {
    final data = _frames.isEmpty ? _poseJson() : {'frames': _frames};
    final json = const JsonEncoder.withIndent('  ').convert(data);
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    _flash(_frames.isEmpty ? 'POSE COPIED' : 'SIGN COPIED');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              TopBar(
                title: 'POSE LAB',
                trailing: PressableLabel(
                  text: 'CLOSE',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(child: AvatarStage(avatar: _avatar)),
              BonePicker(
                parts: _parts,
                selected: _part,
                onSelected: (part) => setState(() => _part = part),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      PressableLabel(
                        text: 'RIGHT',
                        selected: _side == 'right',
                        onTap: () => setState(() => _side = 'right'),
                      ),
                      const SizedBox(width: 22),
                      PressableLabel(
                        text: 'LEFT',
                        selected: _side == 'left',
                        onTap: () => setState(() => _side = 'left'),
                      ),
                    ],
                  ),
                  PressableLabel(
                    text: 'ZOOM',
                    selected: _zoomed,
                    onTap: _toggleZoom,
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PressableLabel(
                    text: 'ADD FRAME ${_frames.length + 1}',
                    onTap: _addFrame,
                  ),
                  PressableLabel(text: 'UNDO', onTap: _undo),
                  PressableLabel(text: 'CLEAR', onTap: _clear),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PressableLabel(text: 'RESET', onTap: _reset),
                  PressableLabel(text: 'COPY', onTap: _copy),
                  PressableLabel(text: 'PLAY', onTap: _play),
                ],
              ),
              for (var i = 0; i < 3; i++)
                AxisSlider(
                  axis: 'XYZ'[i],
                  value: _current[i],
                  onChanged: (value) => _setAxis(i, value),
                ),
              AxisSlider(
                axis: 'TIME',
                value: _gap,
                min: 200,
                max: 1500,
                unit: ' ms',
                onChanged: (value) => setState(() => _gap = value),
              ),
              StatusLine(message: _note),
            ],
          ),
        ),
      ),
    );
  }
}
