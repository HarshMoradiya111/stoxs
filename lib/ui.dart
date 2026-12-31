import 'package:flutter/material.dart';

const bg = Color(0xFF040E24);
const navBg = Color(0xFF0A1630);
const card = Color(0xFF0B1A36);
const line = Color(0xFF34466B);
const gold = Color(0xFFF7C64A);
const green = Color(0xFF2EE56B);
const red = Color(0xFFFF4D4D);
const soft = Color(0xFFC9D1E0);

/// Places a child using the mockup's own pixel coordinates.
Widget at(double x, double y, double w, double h, Widget child) =>
    Positioned(left: x, top: y, width: w, height: h, child: child);

/// Single line of text; shrinks instead of overflowing.
Widget tx(double x, double y, double w, String s, double size,
        {Color color = Colors.white, FontWeight weight = FontWeight.w500, TextAlign align = TextAlign.left, bool italic = false}) =>
    Positioned(
      left: x,
      top: y,
      width: w,
      height: size * 1.4,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: align == TextAlign.center
            ? Alignment.center
            : align == TextAlign.right
                ? Alignment.centerRight
                : Alignment.centerLeft,
        child: Text(s,
            maxLines: 1,
            style: TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.3, fontStyle: italic ? FontStyle.italic : null)),
      ),
    );

Widget ic(double x, double y, double size, IconData icon, [Color color = Colors.white]) =>
    at(x, y, size, size, Icon(icon, size: size, color: color));

Widget img(double x, double y, double w, double h, String name, {BoxFit fit = BoxFit.cover}) =>
    at(x, y, w, h, Image.asset('assets/$name.png', fit: fit));

Widget box(double x, double y, double w, double h,
        {Color color = card, Color border = line, double radius = 18, Gradient? gradient, VoidCallback? onTap}) =>
    at(
      x, y, w, h,
      GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: gradient == null ? color : null,
            gradient: gradient,
            border: Border.all(color: border, width: 2),
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
    );

Widget hit(double x, double y, double w, double h, VoidCallback onTap) =>
    at(x, y, w, h, GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap));

Widget badge(double x, double y) => at(
    x, y, 26, 26,
    const CircleAvatar(backgroundColor: Color(0xFFE53935), child: Text('3', style: TextStyle(fontSize: 16, color: Colors.white))));

/// Rising or falling line with a soft fill.
class Spark extends CustomPainter {
  Spark(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    const ys = [.95, .72, .78, .55, .62, .66, .38, .46, .18, .28, .0];
    final p = Path();
    for (var i = 0; i < ys.length; i++) {
      final o = Offset(s.width * i / (ys.length - 1), ys[i] * s.height * .85);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    final fill = Path.from(p)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [color.withOpacity(.4), color.withOpacity(0)])
              .createShader(Offset.zero & s));
    c.drawPath(
        p,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(Spark old) => old.color != color;
}

Widget spark(double x, double y, double w, double h, [Color color = green]) => at(x, y, w, h, CustomPaint(painter: Spark(color)));

class NavItem {
  const NavItem(this.icon, this.label, [this.onTap]);
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
}

/// Scales a fixed-width design to any phone: body scrolls, nav bar stays pinned.
class ScaledPage extends StatelessWidget {
  const ScaledPage({
    super.key,
    required this.width,
    required this.height,
    required this.body,
    required this.nav,
    required this.selected,
    this.top = 0,
    this.maxWidth = 520,
  });
  final double width, height, top, maxWidth;
  final List<Widget> body;
  final List<NavItem> nav;
  final int selected;

  Widget _scaledBody(double targetW) {
    final contentH = height - top;
    final scale = targetW / width;
    return SizedBox(
      width: targetW,
      height: contentH * scale,
      child: FittedBox(
        fit: BoxFit.fill,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          height: contentH,
          child: ClipRect(
            child: Stack(children: [
              Positioned(
                left: 0,
                top: -top,
                width: width,
                height: height,
                child: Stack(children: body),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _bottomNav(double targetW) {
    final compact = targetW < 360;
    final barH = compact ? 58.0 : 64.0;
    final iconSize = compact ? 22.0 : 25.0;
    final fontSize = compact ? 10.5 : 12.0;

    return Container(
      width: targetW,
      height: barH,
      color: navBg,
      child: Row(
        children: [
          for (var i = 0; i < nav.length; i++)
            Expanded(
              child: InkWell(
                onTap: nav[i].onTap,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(nav[i].icon, size: iconSize, color: i == selected ? gold : soft),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              nav[i].label,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: fontSize,
                                fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                                color: i == selected ? gold : soft,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (i == selected)
                      const Positioned(
                        bottom: 4,
                        left: 14,
                        right: 14,
                        child: SizedBox(height: 2.5, child: ColoredBox(color: gold)),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final targetW = constraints.maxWidth > maxWidth ? maxWidth : constraints.maxWidth;
              return Center(
                child: SizedBox(
                  width: targetW,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          child: _scaledBody(targetW),
                        ),
                      ),
                      Material(color: navBg, child: _bottomNav(targetW)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Moves one block of the wide design to a new place in a phone column.
Widget piece(List<Widget> all, Rect from, double x, double y, double w) => at(
    x, y, w, from.height * w / from.width,
    FittedBox(
      fit: BoxFit.fill,
      child: SizedBox(
        width: from.width,
        height: from.height,
        child: Stack(children: [
          for (final p in all.cast<Positioned>())
            if (p.width! <= from.width && p.height! <= from.height && from.contains(Offset(p.left! + p.width! / 2, p.top! + p.height! / 2)))
              Positioned(left: p.left! - from.left, top: p.top! - from.top, width: p.width, height: p.height, child: p.child),
        ]),
      ),
    ));
