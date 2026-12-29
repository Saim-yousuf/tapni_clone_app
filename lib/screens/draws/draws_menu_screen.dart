import 'package:flutter/material.dart';
import 'package:tapni_app/screens/draws/business_draws_hub_screen.dart';
import 'package:tapni_app/screens/draws/my_draws_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/wa_tools_widgets.dart';

class DrawsMenuScreen extends StatelessWidget {
  const DrawsMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaUi.toolsScaffold,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BarqodyTitleBar(title: 'Draws'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                children: [
                  WaToolsListTile(
                    icon: Icons.campaign_outlined,
                    title: 'Run a draw',
                    subtitle: 'Create giveaways from your profile',
                    onTap: () => Navigator.of(context).push(
                      AppPageRoute(
                        builder: (_) => const BusinessDrawsHubScreen(),
                      ),
                    ),
                  ),
                  WaToolsListTile(
                    icon: Icons.celebration_outlined,
                    title: 'My draws',
                    subtitle: 'Giveaways you joined or won',
                    onTap: () => Navigator.of(
                      context,
                    ).push(AppPageRoute(builder: (_) => const MyDrawsScreen())),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
