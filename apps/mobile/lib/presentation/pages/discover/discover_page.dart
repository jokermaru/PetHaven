import 'package:flutter/material.dart';

import '../../widgets/common/shell_tab_app_bar.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ShellTabAppBar(),
      body: const Center(child: Text('Discover — coming soon')),
    );
  }
}
