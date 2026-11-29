import 'package:material_ui/material_ui.dart';

class HeroText extends Hero {
  HeroText(String text, {super.key, TextStyle? style, String? tag, Key? textKey})
      : super(
          tag: tag ?? text,
          child: Material(
            color: Colors.transparent,
            child: Text(text, key: textKey, style: style),
          ),
        );
}
