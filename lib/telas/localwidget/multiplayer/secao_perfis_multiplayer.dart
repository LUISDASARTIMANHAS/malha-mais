// lib/telas/localwidget/multiplayer/secao_perfis_multiplayer.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/telas/localwidget/perfil/cabecalho_perfil.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Seção de descoberta de perfis da comunidade no modo Multiplayer.
class SecaoPerfisMultiplayer extends StatelessWidget {
  const SecaoPerfisMultiplayer({
    super.key,
    required this.perfis,
    required this.idsAmigos,
    required this.aoVerTodosPerfis,
    required this.aoTocarPerfil,
    required this.aoAdicionarAmigo,
    this.adicionandoId,
  });

  final List<UsuarioBuscaMultiplayer> perfis;
  final Set<String> idsAmigos;
  final VoidCallback aoVerTodosPerfis;
  final ValueChanged<UsuarioBuscaMultiplayer> aoTocarPerfil;
  final ValueChanged<UsuarioBuscaMultiplayer> aoAdicionarAmigo;
  final String? adicionandoId;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Perfis da Comunidade',
                style: tema.titleMedium?.copyWith(
                  color: cores.textoPrimario,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: aoVerTodosPerfis,
              child: Text(
                'Ver tudo →',
                style: tema.labelLarge?.copyWith(
                  color: cores.neon,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (perfis.isEmpty)
          CartaoMalha(
            child: Text(
              'Nenhum perfil da comunidade disponível no momento. Use a busca para encontrar outros atletas.',
              style: tema.bodySmall?.copyWith(
                color: cores.textoSecundarioApp,
              ),
            ),
          )
        else
          SizedBox(
            height: 184,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: perfis.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final perfil = perfis[index];
                final jaAmigo = idsAmigos.contains(perfil.usuarioId);
                return _CardPerfilComunidade(
                  perfil: perfil,
                  jaAmigo: jaAmigo,
                  adicionando: adicionandoId == perfil.usuarioId,
                  aoTocar: () => aoTocarPerfil(perfil),
                  aoAdicionar: () => aoAdicionarAmigo(perfil),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _CardPerfilComunidade extends StatelessWidget {
  const _CardPerfilComunidade({
    required this.perfil,
    required this.jaAmigo,
    required this.adicionando,
    required this.aoTocar,
    required this.aoAdicionar,
  });

  final UsuarioBuscaMultiplayer perfil;
  final bool jaAmigo;
  final bool adicionando;
  final VoidCallback aoTocar;
  final VoidCallback aoAdicionar;

  String _subtituloPublico() {
    final local = [perfil.cidade, perfil.estado]
        .where((e) => e != null && e.trim().isNotEmpty)
        .join(' - ');
    if (local.isNotEmpty) return local;
    if (perfil.modalidades.isNotEmpty) {
      return perfil.modalidades.map((m) => m.rotulo).join(' · ');
    }
    return 'Perfil público';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return SizedBox(
      width: 162,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(18),
          child: CartaoMalha(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AvatarPerfil(
                      nome: perfil.nome,
                      fotoUrl: perfil.fotoUrl,
                      raio: 22,
                    ),
                    if (perfil.ehPrivado)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: cores.cartaoApp,
                            shape: BoxShape.circle,
                            border: Border.all(color: cores.bordaApp),
                          ),
                          child: Icon(
                            Icons.lock_outline,
                            size: 12,
                            color: cores.textoSecundarioApp,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  perfil.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: tema.bodyMedium?.copyWith(
                    color: cores.textoPrimario,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                if (perfil.ehPrivado)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 12,
                        color: cores.textoSecundarioApp,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Perfil privado',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.labelSmall?.copyWith(
                            color: cores.textoSecundarioApp,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    _subtituloPublico(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: tema.labelSmall?.copyWith(
                      color: cores.textoSecundarioApp,
                    ),
                  ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: _construirAcao(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirAcao(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    if (perfil.ehPrivado) {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cores.fundoApp,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cores.bordaApp),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 14,
              color: cores.textoSecundarioApp,
            ),
            const SizedBox(width: 4),
            Text(
              'Privado',
              style: tema.labelMedium?.copyWith(
                color: cores.textoSecundarioApp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (jaAmigo) {
      return OutlinedButton(
        onPressed: null,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: cores.bordaApp),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          'Amigo ✓',
          style: tema.labelMedium?.copyWith(
            color: cores.esmeralda,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return FilledButton(
      onPressed: adicionando ? null : aoAdicionar,
      style: FilledButton.styleFrom(
        backgroundColor: cores.neon,
        foregroundColor: cores.sobreNeon,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: adicionando
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: cores.sobreNeon,
              ),
            )
          : Text(
              'Adicionar',
              style: tema.labelMedium?.copyWith(
                color: cores.sobreNeon,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}
