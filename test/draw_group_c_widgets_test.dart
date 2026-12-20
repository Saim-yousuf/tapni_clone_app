import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/screens/draws/draw_winner_claim_body.dart';
import 'package:tapni_app/screens/draws/user_draw_joined_screen.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

Widget _app(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  const win = DrawWinner(
    rank: 1,
    entryNumber: 1,
    claimCode: 'WIN-1234',
    claimStatus: 'waiting',
    claimDeadline: null,
  );

  testWidgets('winner body shows claim code when waiting', (tester) async {
    await tester.pumpWidget(
      _app(
        const DrawWinnerClaimBody(
          win: win,
          drawTitle: 'Summer giveaway',
          businessName: 'Cafe One',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('WIN-1234'), findsOneWidget);
    expect(find.text('Claim prize'), findsOneWidget);
  });

  testWidgets('winner body hides claim when already claimed', (tester) async {
    await tester.pumpWidget(
      _app(
        const DrawWinnerClaimBody(
          win: DrawWinner(
            rank: 1,
            entryNumber: 2,
            claimCode: 'WIN-9999',
            claimStatus: 'claimed',
          ),
          drawTitle: 'Draw',
          businessName: 'Shop',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Claim prize'), findsNothing);
    expect(find.text('Prize claimed'), findsOneWidget);
  });

  testWidgets('winner body shows expired message', (tester) async {
    await tester.pumpWidget(
      _app(
        const DrawWinnerClaimBody(
          win: DrawWinner(
            rank: 1,
            entryNumber: 3,
            claimCode: '',
            claimStatus: 'expired',
          ),
          drawTitle: 'Draw',
          businessName: 'Shop',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('backup winner'), findsOneWidget);
  });

  testWidgets('win notification card uses trophy and title', (tester) async {
    await tester.pumpWidget(
      _app(
        const DrawWinNotificationCard(
          title: 'You won the draw!',
          body: 'Prize draw, Cafe. Claim within 3 days.',
          timeLabel: '2h',
        ),
      ),
    );
    expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
    expect(find.text('You won the draw!'), findsOneWidget);
  });

  testWidgets('You are in screen shows entry number', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const UserDrawJoinedScreen(
          drawId: 'test-id',
          title: 'Weekend giveaway',
          initialEntryNumber: 248,
          initialTicketCount: 3,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('#0248'), findsOneWidget);
    expect(find.text('Weekend giveaway'), findsOneWidget);
  });
}