import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// As cores do CineMovie, tiradas do protótipo.
/// Um lugar só para elas: nenhuma tela escreve cor na mão.
class Cores {
  Cores._();

  /// Fundo das telas.
  static const fundo = Color(0xFF110E1A);

  /// Campos e superfícies levemente acima do fundo.
  static const superficie = Color(0xFF1A1626);

  /// Cards.
  static const card = Color(0xFF221D30);

  /// Cards em destaque / chip selecionado.
  static const cardAlto = Color(0xFF2C2640);

  /// Bordas e divisórias.
  static const borda = Color(0xFF3A3350);

  /// Lilás da marca: botões, links e palavras em itálico.
  static const lilas = Color(0xFFC7BFFF);

  /// Texto escuro usado em cima do lilás.
  static const roxoEscuro = Color(0xFF2A1C70);

  /// Dourado das estrelas e dos rótulos pequenos.
  static const dourado = Color(0xFFFFC94D);

  /// Texto principal.
  static const texto = Color(0xFFEDE8F5);

  /// Texto secundário.
  static const textoFraco = Color(0xFFB9B1CC);

  /// Erro.
  static const erro = Color(0xFFFFB4AB);

  /// Cores dos "pôsteres de papel" usados quando o filme não tem imagem.
  static const placas = [
    Color(0xFF4A2530),
    Color(0xFF7A4E22),
    Color(0xFF2F5F9E),
    Color(0xFF4E5340),
    Color(0xFF1F3A5F),
    Color(0xFF34503A),
    Color(0xFF8C3F1E),
  ];

  /// Escolhe sempre a mesma cor para o mesmo filme.
  static Color placaDe(int id) => placas[id.abs() % placas.length];
}

/// Tipografia: Fraunces (serifa) nos títulos, Manrope no resto.
class Fontes {
  Fontes._();

  static TextStyle titulo({
    double tamanho = 27,
    FontWeight peso = FontWeight.w500,
    Color cor = Cores.texto,
    bool italico = false,
    double altura = 1.15,
  }) {
    return GoogleFonts.fraunces(
      fontSize: tamanho,
      fontWeight: peso,
      color: cor,
      height: altura,
      fontStyle: italico ? FontStyle.italic : FontStyle.normal,
      letterSpacing: tamanho > 40 ? -1 : null,
    );
  }

  /// Os rótulos pequenos em caixa alta e espaçados ("SESSÃO DE HOJE").
  static TextStyle rotulo({Color cor = Cores.dourado, double tamanho = 12}) {
    return GoogleFonts.manrope(
      fontSize: tamanho,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
      color: cor,
    );
  }
}

/// O tema do app inteiro.
ThemeData montarTema() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Cores.fundo,
    // Manrope como fonte padrão de tudo; os títulos pedem Fraunces à mão.
    fontFamily: GoogleFonts.manrope().fontFamily,
    colorScheme: const ColorScheme.dark(
      primary: Cores.lilas,
      onPrimary: Cores.roxoEscuro,
      secondary: Cores.dourado,
      onSecondary: Cores.roxoEscuro,
      surface: Cores.fundo,
      onSurface: Cores.texto,
      surfaceContainerHighest: Cores.card,
      onSurfaceVariant: Cores.textoFraco,
      outline: Cores.borda,
      error: Cores.erro,
      onError: Cores.roxoEscuro,
    ),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Cores.texto,
      displayColor: Cores.texto,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Cores.fundo,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: Fontes.titulo(tamanho: 21, peso: FontWeight.w600),
      iconTheme: const IconThemeData(color: Cores.texto),
    ),
    cardTheme: CardThemeData(
      color: Cores.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Cores.borda),
      ),
    ),
    // Botão pílula do protótipo: lilás, 56 de altura, texto escuro.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Cores.lilas,
        foregroundColor: Cores.roxoEscuro,
        minimumSize: const Size(0, 56),
        textStyle: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Cores.lilas,
        textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Cores.superficie,
      hintStyle: const TextStyle(color: Cores.textoFraco),
      labelStyle: const TextStyle(color: Cores.textoFraco),
      counterStyle: const TextStyle(color: Cores.textoFraco, fontSize: 11),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Cores.borda),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Cores.borda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Cores.lilas, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Cores.erro),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Cores.erro, width: 2),
      ),
    ),
    // Sem isto o segmento escolhido sai dourado (cor secundária) e foge
    // da identidade lilás do resto do app.
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? Cores.lilas
              : Cores.superficie,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? Cores.roxoEscuro
              : Cores.texto,
        ),
        side: const WidgetStatePropertyAll(BorderSide(color: Cores.borda)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Cores.superficie,
      selectedColor: Cores.lilas,
      side: const BorderSide(color: Cores.borda),
      labelStyle: GoogleFonts.manrope(
        fontWeight: FontWeight.w700,
        fontSize: 14,
        color: Cores.texto,
      ),
      shape: const StadiumBorder(),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: Cores.lilas,
      unselectedLabelColor: Cores.textoFraco,
      indicatorColor: Cores.lilas,
      dividerColor: Cores.borda,
      labelStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700),
      unselectedLabelStyle: GoogleFonts.manrope(fontWeight: FontWeight.w600),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Cores.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Cores.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Cores.cardAlto,
      contentTextStyle: GoogleFonts.manrope(color: Cores.texto),
      actionTextColor: Cores.lilas,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: Cores.lilas,
      thumbColor: Cores.lilas,
      inactiveTrackColor: Cores.borda,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Cores.lilas,
    ),
    dividerTheme: const DividerThemeData(color: Cores.borda),
  );
}
