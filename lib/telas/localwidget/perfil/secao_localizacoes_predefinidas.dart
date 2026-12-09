import 'package:flutter/material.dart';
import 'package:malhamais/dominio/perfil_usuario.dart';
import 'package:malhamais/telas/localwidget/perfil/cartao_malha.dart';

class SecaoLocalizacoesPredefinidas extends StatelessWidget {
  const SecaoLocalizacoesPredefinidas({
    super.key,
    required this.localizacoes,
    required this.aoAdicionar,
    required this.aoRemover,
  });

  final List<LocalizacaoPredefinida> localizacoes;
  final VoidCallback aoAdicionar;
  final ValueChanged<LocalizacaoPredefinida> aoRemover;

  @override
  Widget build(BuildContext context) {
    return CartaoMalha(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Localizações predefinidas',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: 'Adicionar localização',
                onPressed: localizacoes.length >= 30 ? null : aoAdicionar,
                icon: const Icon(Icons.add_location_alt_outlined),
              ),
            ],
          ),
          if (localizacoes.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Salve casa, trabalho ou outros lugares para adicioná-los '
                'rapidamente às rotas das atividades.',
              ),
            )
          else
            for (final local in localizacoes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.place_outlined),
                title: Text(local.rotulo),
                subtitle: Text(local.enderecoFormatado),
                trailing: IconButton(
                  tooltip: 'Remover ${local.rotulo}',
                  onPressed: () => aoRemover(local),
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
          if (localizacoes.length >= 30)
            const Text('Limite de 30 localizações atingido.'),
        ],
      ),
    );
  }
}
