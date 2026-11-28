import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

/// Thème de l'app : fonds chauds et calmes, un seul vert pour l'action.
class AppTheme {
  AppTheme._();

  // Fonds
  static const Color bg = Color(0xFFF7F4EE);
  static const Color card = Color(0xFFFDFBF7);
  static const Color raised = Color(0xFFEFE9DF);

  // Textes
  static const Color text = Color(0xFF1F1B16);
  static const Color text2 = Color(0xFF5E554A);
  static const Color muted = Color(0xFF7B7266);

  // Bordures fines : texte principal à 8 % (14 % pour champs et boutons secondaires)
  static const Color line = Color(0x141F1B16);
  static const Color lineStrong = Color(0x241F1B16);

  // Unique accent : bouton principal, élément sélectionné, icône du ticket
  static const Color accent = Color(0xFF3F6B2B);
  static const Color accentPressed = Color(0xFF355A24);

  static const Duration fast = Duration(milliseconds: 150);

  /// DM Mono à chasse fixe : horaires, prix, quantités.
  static TextStyle mono({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w500,
    Color color = text,
  }) =>
      GoogleFonts.dmMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: accent,
      onPrimary: Colors.white,
      // Les anciens fonds verts / turquoise deviennent des surfaces neutres.
      primaryContainer: raised,
      onPrimaryContainer: text,
      secondary: text2,
      onSecondary: Colors.white,
      secondaryContainer: raised,
      onSecondaryContainer: text,
      tertiary: text2,
      onTertiary: Colors.white,
      tertiaryContainer: raised,
      onTertiaryContainer: text,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),
      surface: bg,
      onSurface: text,
      onSurfaceVariant: text2,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: raised,
      surfaceContainerHighest: raised,
      outline: muted,
      outlineVariant: line,
      inverseSurface: text,
      onInverseSurface: card,
      inversePrimary: Color(0xFFA9CF92),
      shadow: Colors.black,
      scrim: Colors.black,
      surfaceTint: Colors.transparent,
    );

    // Graisses 400 et 500 seulement : la hiérarchie se fait par la taille.
    final textTheme = GoogleFonts.figtreeTextTheme().apply(
      bodyColor: text,
      displayColor: text,
    );

    const r8 = BorderRadius.all(Radius.circular(8));
    const r10 = BorderRadius.all(Radius.circular(10));
    const r16 = BorderRadius.all(Radius.circular(16));

    ButtonStyle pressed(ButtonStyle s) =>
        s.copyWith(animationDuration: fast);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      // Boutons retour / fermer automatiques : mêmes icônes au trait fin.
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(LucideIcons300.arrowLeft),
        closeButtonIconBuilder: (_) => const Icon(LucideIcons300.x),
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
      iconTheme: const IconThemeData(color: text2, size: 20),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: text,
        iconTheme: const IconThemeData(color: text2, size: 20),
        actionsIconTheme: const IconThemeData(color: text2, size: 20),
        titleTextStyle: textTheme.titleMedium
            ?.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      cardTheme: const CardThemeData(
        color: card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: r16,
          side: BorderSide(color: line),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: pressed(FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: accent,
          foregroundColor: Colors.white,
          textStyle: textTheme.labelLarge
              ?.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
          shape: const RoundedRectangleBorder(borderRadius: r10),
        ).copyWith(
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) return line;
            if (s.contains(WidgetState.pressed) ||
                s.contains(WidgetState.hovered)) {
              return accentPressed;
            }
            return accent;
          }),
        )),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: pressed(OutlinedButton.styleFrom(
          foregroundColor: text,
          side: const BorderSide(color: lineStrong),
          shape: const RoundedRectangleBorder(borderRadius: r10),
        )),
      ),
      textButtonTheme: TextButtonThemeData(
        style: pressed(TextButton.styleFrom(
          foregroundColor: text2,
          shape: const RoundedRectangleBorder(borderRadius: r10),
        )),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: pressed(IconButton.styleFrom(
          foregroundColor: text2,
          iconSize: 20,
          shape: const RoundedRectangleBorder(borderRadius: r10),
        )),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: raised,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: text2),
        border: OutlineInputBorder(
          borderRadius: r10,
          borderSide: BorderSide(color: lineStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: r10,
          borderSide: BorderSide(color: lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: r10,
          borderSide: BorderSide(color: accent),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: text,
        side: const BorderSide(color: lineStrong),
        shape: const RoundedRectangleBorder(borderRadius: r8),
        labelStyle: textTheme.labelLarge?.copyWith(color: text2),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: r16),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: text,
        shape: RoundedRectangleBorder(borderRadius: r10),
      ),
      listTileTheme: const ListTileThemeData(iconColor: text2),
    );
  }
}
