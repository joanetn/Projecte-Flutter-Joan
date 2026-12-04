import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class PerfilInformacionCard extends StatelessWidget {
  const PerfilInformacionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.language, color: AppColores.colorPrincipal),
            title: Text('Idioma'),
            subtitle: Text('Español (Castellà)'),
          ),
          Divider(height: 1),
          ListTile(
            leading: Icon(Icons.info_outline, color: AppColores.colorPrincipal),
            title: Text('Sobre la aplicación'),
            subtitle: Text(
              'Demo PMDM - Gestión y reserva de espacios simulados',
            ),
          ),
        ],
      ),
    );
  }
}
