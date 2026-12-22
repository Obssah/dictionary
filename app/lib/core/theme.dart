import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

export 'tokens.g.dart' show Type, lightColours;

/// Each part of the app has one wall colour, like the painted alleys of Harar.
enum Area { learn, dictionary, practice, culture, me }

@immutable
class AreaColours {
  const AreaColours({required this.wall, required this.on, required this.tint, required this.ink});
  final Color wall, on, tint, ink;
}

@immutable
class Colours {
  const Colours({
    required this.bg, required this.surface, required this.line, required this.control, required this.text, required this.muted, //
    required this.success, required this.successTint, required this.successInk, required this.error, required this.errorTint, required this.errorInk, required this.onFeedback, required this.areas,
  });
  final Color bg, surface, line, control, text, muted, success, successTint, successInk, error, errorTint, errorInk, onFeedback;
  final Map<Area, AreaColours> areas;
}

const fallbackFonts = ['Noto Sans', 'Noto Sans Ethiopic', 'Noto Naskh Arabic'];

ThemeData themeFor(Brightness brightness, [Area area = Area.learn]) {
  final c = brightness == Brightness.dark ? darkColours : lightColours, a = c.areas[area]!;
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const padding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
  TextStyle style(TextStyle s) => s.copyWith(color: c.text, fontFamily: 'Onest', fontFamilyFallback: fallbackFonts);
  final heading = style(Type.heading);
  return ThemeData(
    brightness: brightness,
    fontFamily: 'Onest',
    fontFamilyFallback: fallbackFonts,
    colorScheme: ColorScheme(brightness: brightness, primary: a.wall, onPrimary: a.on, secondary: a.ink, onSecondary: c.bg, error: c.error, onError: c.onFeedback, surface: c.bg, onSurface: c.text, outline: c.control, surfaceTint: Colors.transparent),
    scaffoldBackgroundColor: c.bg,
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    splashFactory: InkSparkle.splashFactory,
    textTheme: TextTheme(displaySmall: style(Type.display), titleLarge: style(Type.title), titleMedium: heading, bodyLarge: style(Type.body), bodyMedium: style(Type.body), bodySmall: style(Type.small).copyWith(color: c.muted), labelLarge: heading, labelSmall: style(Type.caption)),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(44, 52), padding: padding, shape: shape, textStyle: heading, backgroundColor: a.wall, foregroundColor: a.on, disabledBackgroundColor: c.surface, disabledForegroundColor: c.muted),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(44, 52), padding: padding, shape: shape, textStyle: heading, foregroundColor: c.text, side: BorderSide(color: c.control, width: 2))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(44, 44), textStyle: heading.copyWith(fontSize: 16), foregroundColor: a.ink)),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(44, 44))),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: style(Type.body).copyWith(color: c.muted),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.control, width: 2)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: a.ink, width: 3)),
    ),
    snackBarTheme: SnackBarThemeData(backgroundColor: c.text, contentTextStyle: style(Type.body).copyWith(color: c.bg), actionTextColor: c.bg, behavior: SnackBarBehavior.floating),
    dialogTheme: DialogThemeData(backgroundColor: c.bg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: a.ink),
    extensions: [Look(c, a)],
  );
}

/// Android slides pages in even when the person asked for less motion. This shows them at once.
class StillPages extends PageTransitionsBuilder {
  const StillPages();
  @override
  Duration get transitionDuration => Duration.zero;
  @override
  Duration get reverseTransitionDuration => Duration.zero;
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) => child;
}

/// The colours in use here: `context.look.c` for the theme, `context.look.a` for the area.
class Look extends ThemeExtension<Look> {
  const Look(this.c, this.a);
  final Colours c;
  final AreaColours a;
  @override
  Look copyWith() => this;
  @override
  Look lerp(Look? other, double t) => t < .5 ? this : other ?? this;
}

extension LookOf on BuildContext {
  Look get look => Theme.of(this).extension<Look>()!;
}

/// Paints everything below it in the colours of one area.
class InArea extends StatelessWidget {
  const InArea(this.area, {super.key, required this.child});
  final Area area;
  final Widget child;
  @override
  Widget build(BuildContext context) => Theme(data: themeFor(Theme.of(context).brightness, area), child: child);
}
