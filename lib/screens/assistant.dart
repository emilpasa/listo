import 'package:flutter/material.dart';

import '../l10n.dart';
import 'common.dart';

class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.t('nav.ai'))),
        body: EmptyState(
          icon: Icons.auto_awesome,
          text: '${context.t('ai.title')}\n\n${context.t('ai.body')}',
        ),
      );
}
