import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'photo_board_geometry.dart';

/// Samples the original board photograph onto an upright, evenly spaced grid.
class BoardSurface extends StatefulWidget {
  const BoardSurface({super.key});

  @override
  State<BoardSurface> createState() => _BoardSurfaceState();
}

class _BoardSurfaceState extends State<BoardSurface> {
  ImageStream? _stream;
  ImageInfo? _photo;
  late final _listener = ImageStreamListener(_loaded);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = const AssetImage('assets/art/playing-table.jpg')
        .resolve(createLocalImageConfiguration(context));
    if (_stream?.key == next.key) return;
    _stream?.removeListener(_listener);
    _stream = next..addListener(_listener);
  }

  void _loaded(ImageInfo image, bool synchronous) {
    final old = _photo;
    if (synchronous) {
      _photo = image;
    } else {
      setState(() => _photo = image);
    }
    old?.dispose();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _photo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Upright wooden Chowka Bara board with four crossed safe squares and a central lotus',
    child: RepaintBoundary(
      child: CustomPaint(painter: _UprightWood(_photo?.image)),
    ),
  );
}

class _UprightWood extends CustomPainter {
  final ui.Image? photo;
  _UprightWood(this.photo);

  // The first and last samples fall inside the wooden frame. Each of the six
  // interior samples sits on a photographed brass line. Mapping those lines
  // to the exact play grid corrects both the camera angle and foreshortening.
  static const _u = [-.040, 0.0, .196, .393, .597, .798, 1.0, 1.040];
  static const _v = [-.039, 0.0, .195, .390, .586, .785, 1.0, 1.040];
  static final _mesh = _buildMesh();

  static ui.Vertices _buildMesh() {
    final positions = <Offset>[], texture = <Offset>[], indices = <int>[];
    final ticks = [
      PhotoBoardGeometry.frameInset,
      for (var i = 0; i <= 5; i++) PhotoBoardGeometry.point(i.toDouble(), 0).dx,
      1 - PhotoBoardGeometry.frameInset,
    ];
    for (var r = 0; r < ticks.length; r++) {
      for (var c = 0; c < ticks.length; c++) {
        positions.add(Offset(ticks[c], ticks[r]));
        final top = Offset.lerp(
          const Offset(360, 116),
          const Offset(1124, 271),
          _u[c],
        )!;
        final bottom = Offset.lerp(
          const Offset(124, 839),
          const Offset(972, 1010),
          _u[c],
        )!;
        texture.add(Offset.lerp(top, bottom, _v[r])!);
        if (r < ticks.length - 1 && c < ticks.length - 1) {
          final a = r * ticks.length + c, b = a + ticks.length;
          indices.addAll([a, a + 1, b + 1, a, b + 1, b]);
        }
      }
    }
    return ui.Vertices(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: texture,
      indices: indices,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final frame = PhotoBoardGeometry.frame;
    final box = Rect.fromLTRB(
      frame.left * size.width,
      frame.top * size.height,
      frame.right * size.width,
      frame.bottom * size.height,
    );
    final shape = RRect.fromRectAndRadius(
      box,
      Radius.circular(size.width * .009),
    );
    canvas.drawShadow(
      Path()..addRRect(shape),
      const Color(0xc600100a),
      5,
      false,
    );
    canvas.drawRRect(shape, Paint()..color = const Color(0xff663813));
    final image = photo;
    if (image == null) return;
    canvas.save();
    canvas.clipRRect(shape);
    canvas.scale(size.width, size.height);
    final shader = ui.ImageShader(
      image,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.medium,
    );
    canvas.drawVertices(_mesh, BlendMode.srcOver, Paint()..shader = shader);
    shader.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_UprightWood old) => old.photo != photo;
}
