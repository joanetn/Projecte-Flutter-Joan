import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'components/not_found/not_found_content.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.ruta});

  final String? ruta;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NotFoundContent(
        ruta: ruta,
        onGoHome: () => context.go('/espacios'),
      ),
    );
  }
}
