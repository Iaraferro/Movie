import 'package:flutter/material.dart';
import '../models/tipo_registro.dart';
import '../theme/app_theme.dart';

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

  bool get _semImagem => url.trim().isEmpty;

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
          // Sem o fill a coluna não ganha altura e o alinhamento não vale.
          Positioned.fill(
            child: _compacta ? _buildMiniatura() : _buildCartaz(),
          ),
        ],
      ),
    );
  }

  Widget _buildCartaz() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Rotulo('CineMovie apresenta', cor: Colors.white70, tamanho: 9),
        if (carregando) _buildRodinha(),
        Text(
          titulo,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: Fontes.titulo(
            tamanho: 19,
            peso: FontWeight.w700,
            cor: Colors.white,
            altura: 1.05,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniatura() {
    if (carregando) return Center(child: _buildRodinha());

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.movie_outlined, size: 20, color: Colors.white54),
        const SizedBox(height: 6),
        Text(
          titulo,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: Fontes.titulo(
            tamanho: 11,
            peso: FontWeight.w700,
            cor: Colors.white,
            altura: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildRodinha() {
    return const Center(
      child: SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
      ),
    );
  }
}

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

class NotaEstrela extends StatelessWidget {
  final String? texto;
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
    if (texto == null) {
      return Text(
        sufixo ?? 'Sem nota ainda',
        style: TextStyle(fontSize: tamanho, color: Cores.textoFraco),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star, color: Cores.dourado, size: tamanho + 1),
        const SizedBox(width: 4),
        Text(
          texto!,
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

IconData iconeDoTipo(TipoRegistro tipo) {
  switch (tipo) {
    case TipoRegistro.quero:
      return Icons.bookmark_add_outlined;
    case TipoRegistro.assistido:
      return Icons.visibility;
    case TipoRegistro.nunca:
      return Icons.block;
  }
}
