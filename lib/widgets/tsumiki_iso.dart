import 'dart:math';
import 'package:flutter/material.dart';

// つみ木を ななめうえから 見た ず。 h[y][x] = つんである かず (y=0 が てまえ)。
// yaw = よこに まわす かくど、 pitch = うえから 見る かくど (0 = よこ、 π/2 = ま上)
class TsumikiIso extends StatelessWidget {
  final List<List<int>> h;
  final double yaw;
  final double pitch;
  final double height;
  const TsumikiIso({super.key, required this.h, this.yaw = -0.55, this.pitch = 0.62, this.height = 220});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _IsoPainter(h, yaw, pitch)),
    );
  }
}

class _Cube {
  final int x, y, z;
  final double depth;
  _Cube(this.x, this.y, this.z, this.depth);
}

class _IsoPainter extends CustomPainter {
  final List<List<int>> h;
  final double yaw;
  final double pitch;
  _IsoPainter(this.h, this.yaw, this.pitch);

  @override
  void paint(Canvas canvas, Size size) {
    final ny = h.length;
    if (ny == 0) return;
    final nx = h.first.length;
    var maxZ = 1;
    for (final r in h) {
      for (final v in r) {
        if (v > maxZ) maxZ = v;
      }
    }
    final cx = nx / 2, cy = ny / 2, cz = maxZ / 2;
    final cyw = cos(yaw), syw = sin(yaw), cp = cos(pitch), sp = sin(pitch);
    final radius = 0.5 * sqrt((nx * nx + ny * ny + maxZ * maxZ).toDouble());
    final scale = min(size.width, size.height) / (radius * 2 * 1.12);
    final ox = size.width / 2, oy = size.height / 2;

    double yr(double x, double y) => (x - cx) * syw + (y - cy) * cyw;
    double xr(double x, double y) => (x - cx) * cyw - (y - cy) * syw;
    Offset proj(double x, double y, double z) =>
        Offset(ox + xr(x, y) * scale, oy - ((z - cz) * cp + yr(x, y) * sp) * scale);
    double depthOf(double x, double y, double z) => yr(x, y) * cp - (z - cz) * sp;

    final cubes = <_Cube>[];
    for (var y = 0; y < ny; y++) {
      for (var x = 0; x < nx; x++) {
        for (var z = 0; z < h[y][x]; z++) {
          cubes.add(_Cube(x, y, z, depthOf(x + 0.5, y + 0.5, z + 0.5)));
        }
      }
    }
    cubes.sort((a, b) => b.depth.compareTo(a.depth));

    final stroke = Paint()
      ..color = const Color(0xFF6D4C41)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round;

    void face(List<List<double>> pts, Color c) {
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final o = proj(pts[i][0], pts[i][1], pts[i][2]);
        if (i == 0) {
          path.moveTo(o.dx, o.dy);
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      path.close();
      canvas.drawPath(path, Paint()..color = c);
      canvas.drawPath(path, stroke);
    }

    for (final c in cubes) {
      final x = c.x.toDouble(), y = c.y.toDouble(), z = c.z.toDouble();
      // よこの めん (カメラの ほうを むいて いる ものだけ)
      // [ほうせん x, ほうせん y, てん ...]
      final sides = <List<dynamic>>[
        [0.0, -1.0, [[x, y, z], [x + 1, y, z], [x + 1, y, z + 1], [x, y, z + 1]]],
        [0.0, 1.0, [[x, y + 1, z], [x + 1, y + 1, z], [x + 1, y + 1, z + 1], [x, y + 1, z + 1]]],
        [-1.0, 0.0, [[x, y, z], [x, y + 1, z], [x, y + 1, z + 1], [x, y, z + 1]]],
        [1.0, 0.0, [[x + 1, y, z], [x + 1, y + 1, z], [x + 1, y + 1, z + 1], [x + 1, y, z + 1]]],
      ];
      for (final s in sides) {
        final nxn = s[0] as double, nyn = s[1] as double;
        final nyr = nxn * syw + nyn * cyw;
        if (nyr < -1e-6 && cp > 1e-6) {
          final pts = [for (final p in (s[2] as List)) [for (final v in (p as List)) (v as num).toDouble()]];
          face(pts, nxn != 0 ? const Color(0xFFFFB74D) : const Color(0xFFFFCC80));
        }
      }
      if (sp > 1e-6) {
        face([
          [x, y, z + 1],
          [x + 1, y, z + 1],
          [x + 1, y + 1, z + 1],
          [x, y + 1, z + 1],
        ], const Color(0xFFFFE082));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IsoPainter old) => old.yaw != yaw || old.pitch != pitch || old.h != h;
}

// 🎬 まわして 見る ヒント。 ボタンで まえ・みぎ・うしろ・ひだり・うえ から 見られる。ゆびで ドラッグも できる。
class TsumikiAnimDialog extends StatefulWidget {
  final String lang;
  final List<List<int>> h;
  const TsumikiAnimDialog({super.key, required this.lang, required this.h});

  @override
  State<TsumikiAnimDialog> createState() => _TsumikiAnimDialogState();
}

class _TsumikiAnimDialogState extends State<TsumikiAnimDialog> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;
  double _yaw = -0.55;
  double _pitch = 0.62;
  double _fromYaw = -0.55, _fromPitch = 0.62, _toYaw = -0.55, _toPitch = 0.62;
  String _label = '';

  String _t(String ja, String en, String vi) => widget.lang == 'ja' ? ja : (widget.lang == 'en' ? en : vi);

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _ctl.addListener(() {
      final k = Curves.easeInOut.transform(_ctl.value);
      setState(() {
        _yaw = _fromYaw + (_toYaw - _fromYaw) * k;
        _pitch = _fromPitch + (_toPitch - _fromPitch) * k;
      });
    });
    _label = _t('ななめ うえから', 'From diagonally above', 'Nhìn chéo từ trên');
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _go(double yaw, double pitch, String label, {int ms = 700, bool exact = false}) {
    _ctl.stop();
    _fromYaw = _yaw;
    _fromPitch = _pitch;
    if (exact) {
      _toYaw = yaw;
    } else {
      var d = yaw - _yaw;
      while (d > pi) {
        d -= 2 * pi;
      }
      while (d < -pi) {
        d += 2 * pi;
      }
      _toYaw = _yaw + d;
    }
    _toPitch = pitch;
    _ctl.duration = Duration(milliseconds: ms);
    setState(() => _label = label);
    _ctl.forward(from: 0);
  }

  Widget _btn(String text, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.all(3),
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), minimumSize: const Size(0, 36)),
          child: Text(text, style: const TextStyle(fontSize: 14)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🎬🐻', style: TextStyle(fontSize: 34)),
            Text(_t('まわして 見て みよう！', 'Turn it around!', 'Xoay để xem nào!'),
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              _t('ボタンで 正めん・右・ま上… から 見られるよ。ゆびで ぐるぐる まわしても いいよ。見えない うらがわには どんな つみ木が あるか かんがえよう。',
                  'Use the buttons to look from the front, right, top... You can also drag to turn it. Think about the blocks you cannot see.',
                  'Bấm nút để nhìn từ phía trước, bên phải, phía trên… Cũng có thể kéo ngón tay để xoay. Hãy nghĩ xem phía sau có những khối gỗ nào mà ta không thấy.'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black54),
            ),
            const SizedBox(height: 6),
            Text(_label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF5D4037))),
            GestureDetector(
              onPanUpdate: (d) {
                _ctl.stop();
                setState(() {
                  _yaw += d.delta.dx * 0.012;
                  _pitch = (_pitch - d.delta.dy * 0.01).clamp(0.05, 1.5707).toDouble();
                  _label = _t('じぶんで まわして いるよ', 'Turning it yourself', 'Con đang tự xoay');
                });
              },
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, width: 2),
                ),
                child: TsumikiIso(h: widget.h, yaw: _yaw, pitch: _pitch, height: 250),
              ),
            ),
            Wrap(alignment: WrapAlignment.center, children: [
              _btn(_t('ななめ', 'Diagonal', 'Chéo'), () => _go(-0.55, 0.62, _t('ななめ うえから', 'From diagonally above', 'Nhìn chéo từ trên'))),
              _btn(_t('正めん', 'Front', 'Trước'), () => _go(0, 0.0001 + 0.02, _t('正めんから 見る', 'Looking from the front', 'Nhìn từ phía trước (正めん)'))),
              _btn(_t('右', 'Right', 'Phải'), () => _go(-pi / 2, 0.02, _t('右から 見る', 'Looking from the right', 'Nhìn từ bên phải (右)'))),
              _btn(_t('うしろ', 'Back', 'Sau'), () => _go(pi, 0.02, _t('うしろから 見る', 'Looking from behind', 'Nhìn từ phía sau'))),
              _btn(_t('ひだり', 'Left', 'Trái'), () => _go(pi / 2, 0.02, _t('ひだりから 見る', 'Looking from the left', 'Nhìn từ bên trái'))),
              _btn(_t('ま上', 'Top', 'Trên'), () => _go(0, 1.5707, _t('ま上から 見る', 'Looking from straight above', 'Nhìn thẳng từ trên xuống (ま上)'))),
              _btn(_t('🔄 ぐるっと', '🔄 Spin', '🔄 Xoay vòng'),
                  () => _go(_yaw + 2 * pi, 0.62, _t('ぐるっと まわるよ', 'Spinning around', 'Đang xoay một vòng'), ms: 4500, exact: true)),
            ]),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_t('とじる', 'Close', 'Đóng')),
            ),
          ]),
        ),
      ),
    );
  }
}
