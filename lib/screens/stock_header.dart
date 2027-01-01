import 'package:flutter/material.dart';
import '../ui.dart';

/// Brand bar shared by the two Reliance screens.
List<Widget> brandBar(double logoX) => [
      img(logoX, 18, 92, 82, 'logo', fit: BoxFit.contain),
      at(logoX + 108, 18, 280, 52, const FittedBox(
        alignment: Alignment.centerLeft,
        child: Text.rich(TextSpan(style: TextStyle(fontSize: 42, fontWeight: FontWeight.w800, color: Colors.white), children: [
          TextSpan(text: 'JAN '),
          TextSpan(text: 'NIVESH', style: TextStyle(color: gold)),
        ])),
      )),
      tx(logoX + 108, 68, 310, 'Invest Smart... Grow Together...', 20),
    ];
