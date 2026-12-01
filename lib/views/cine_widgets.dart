import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// O nome do app: "Cine" reto e "Movie" em itálico lilás.
class LogoCineMovie extends StatelessWidget {
  final double tamanho;

  const LogoCineMovie({super.key, this.tamanho = 48});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Cine',
            style: Fontes.titulo(tamanho: tamanho, peso: FontWeight.w700),
          ),
          TextSpan(
            text: 'Movie',
            style: Fontes.titulo(
              tamanho: tamanho,
              peso: FontWeight.w500,
              cor: Cores.lilas,
              italico: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// O quadradinho lilás inclinado com o ícone de ingresso.
class SeloLogo extends StatelessWidget {
  final double tamanho;

  const SeloLogo({super.key, this.tamanho = 60});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.105, // ~ -6 graus
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          color: Cores.lilas,
          borderRadius: BorderRadius.circular(tamanho * 0.3),
        ),
        child: Icon(
          Icons.local_activity_outlined,
          size: tamanho * 0.53,
          color: Cores.roxoEscuro,
        ),
      ),
    );
  }
}

/// Um rótulo pequeno em caixa alta, como "SESSÃO DE HOJE".
class Rotulo extends StatelessWidget {
  final String texto;
  final Color cor;
  final double tamanho;

  const Rotulo(
    this.texto, {
    super.key,
    this.cor = Cores.dourado,
    this.tamanho = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      texto.toUpperCase(),
      style: Fontes.rotulo(cor: cor, tamanho: tamanho),
    );
  }
}

/// O pôster do filme com os cantos do protótipo.
///
/// Se a imagem não existir ou falhar, no lugar aparece a "placa de papel":
/// um cartaz colorido com o título, do jeito que o protótipo desenhou.
class PosterFilme extends StatelessWidget {
  final String url;
  final String titulo;
  final int id;
  final double? largura;
  final double? altura;
  final double raio;

  const PosterFilme({
    super.key,
    required this.url,
    required this.titulo,
    required this.id,
    this.largura,
    this.altura,
    this.raio = 12,
  });

  /// Os models devolvem um link de imagem cinza do placehold.co quando o
  /// filme não tem pôster. Esse link carrega sem erro, então precisamos
  /// reconhecê-lo aqui para mostrar a placa no lugar do retângulo vazio.
  bool get _semImagem => url.isEmpty || url.contains('placehold.co');

  @override
  Widget build(BuildContext context) {
    if (_semImagem) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(raio),
        child: _PlacaFilme(
          titulo: titulo,
          id: id,
          largura: largura,
          altura: altura,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: Image.network(
        url,
        width: largura,
        height: altura,
        fit: BoxFit.cover,
        loadingBuilder: (context, filho, progresso) {
          if (progresso == null) return filho;
          return _PlacaFilme(
            titulo: titulo,
            id: id,
            largura: largura,
            altura: altura,
            carregando: true,
          );
        },
        errorBuilder: (context, erro, pilha) => _PlacaFilme(
          titulo: titulo,
          id: id,
          largura: largura,
          altura: altura,
        ),
      ),
    );
  }
}

class _PlacaFilme extends StatelessWidget {
  final String titulo;
  final int id;
  final double? largura;
  final double? altura;
  final bool carregando;

  const _PlacaFilme({
    required this.titulo,
    required this.id,
    this.largura,
    this.altura,
    this.carregando = false,
  });

  /// Em miniatura (card da lista) o rótulo e a moldura não cabem:
  /// fica só a cor e o título, menor.
  bool get _compacta => largura != null && largura! < 110;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largura,
      height: altura,
      color: Cores.placaDe(id),
      padding: _compacta
          ? const EdgeInsets.all(8)
          : const EdgeInsets.fromLTRB(13, 16, 13, 14),
      child: Stack(
        children: [
          // Moldura branca fininha por dentro, como no protótipo.
          if (!_compacta)
            Positioned.fill(
              left: -7,
              right: -7,
              top: -10,
              bottom: -8,
              child: Container(
                margin: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white24),
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!_compacta)
                const Rotulo(
                  'CineMovie apresenta',
                  cor: Colors.white70,
                  tamanho: 9,
                )
              else
                const SizedBox.shrink(),
              if (carregando)
                const Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white70,
                    ),
                  ),
                ),
              Text(
                titulo,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Fontes.titulo(
                  tamanho: _compacta ? 11 : 19,
                  peso: FontWeight.w700,
                  cor: Colors.white,
                  altura: 1.05,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// O "carregando" do app, com a piadinha do protótipo.
/// Usado na Home, na Busca e no Diário para as três esperarem igual.
class CarregandoView extends StatelessWidget {
  final String texto;

  const CarregandoView({super.key, this.texto = 'Rebobinando o rolo de filme'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(texto, style: const TextStyle(color: Cores.textoFraco)),
        ],
      ),
    );
  }
}

/// A nota com a estrela dourada, usada na Home, na Busca e no Diário.
class NotaEstrela extends StatelessWidget {
  final String texto;
  final String? sufixo;
  final double tamanho;

  const NotaEstrela({
    super.key,
    required this.texto,
    this.sufixo,
    this.tamanho = 13,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star, color: Cores.dourado, size: tamanho + 1),
        const SizedBox(width: 4),
        Text(
          texto,
          style: TextStyle(fontSize: tamanho, fontWeight: FontWeight.w700),
        ),
        if (sufixo != null)
          Text(
            ' · $sufixo',
            style: TextStyle(fontSize: tamanho, color: Cores.textoFraco),
          ),
      ],
    );
  }
}
