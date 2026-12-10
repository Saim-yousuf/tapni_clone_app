import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/providers/leads_provider.dart';
import 'package:tapni_app/screens/business/business_earnings_wallet_screen.dart';
import 'package:tapni_app/screens/business/business_home_tab.dart';
import 'package:tapni_app/screens/orders/orders_list_screen.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/biz_ui.dart';

class BusinessSuiteShellScreen extends StatefulWidget {
  const BusinessSuiteShellScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<BusinessSuiteShellScreen> createState() =>
      _BusinessSuiteShellScreenState();
}

class _BusinessSuiteShellScreenState extends State<BusinessSuiteShellScreen> {
  late int _tab = widget.initialTab.clamp(0, 2);
  int _ordersTick = 0;

  @override
  Widget build(BuildContext context) {
    final unread = context
        .watch<LeadsProvider>()
        .notifications
        .where((n) => n['type'] == 'catalog_order' && n['isRead'] == false)
        .length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            const BusinessHomeTab(),
            OrdersListScreen(
              isBusinessView: true,
              embedded: true,
              refreshTick: _ordersTick,
            ),
            const BusinessEarningsWalletScreen(embedded: true),
          ],
        ),
      ),
      bottomNavigationBar: _SuiteNav(
        index: _tab,
        ordersBadge: unread,
        onSelect: (i) => setState(() {
          _tab = i;
          if (i == 1) _ordersTick++;
        }),
      ),
    );
  }
}

class _SuiteNav extends StatelessWidget {
  const _SuiteNav({
    required this.index,
    required this.ordersBadge,
    required this.onSelect,
  });

  final int index;
  final int ordersBadge;
  final ValueChanged<int> onSelect;

  static const _items = [
    ('Home', Icons.grid_view_outlined, Icons.grid_view_rounded),
    ('Orders', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    (
      'Earnings',
      Icons.account_balance_wallet_outlined,
      Icons.account_balance_wallet_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: BizUi.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onSelect(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Badge(
                          isLabelVisible: i == 1 && ordersBadge > 0,
                          backgroundColor: Colors.black,
                          label: Text(
                            ordersBadge > 99 ? '99+' : '$ordersBadge',
                          ),
                          child: Icon(
                            i == index ? _items[i].$3 : _items[i].$2,
                            size: 24,
                            color: i == index ? Colors.black : BizUi.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].$1,
                          style: WaUi.caption.copyWith(
                            fontSize: 11,
                            fontWeight:
                                i == index ? FontWeight.w800 : FontWeight.w600,
                            color: i == index ? Colors.black : BizUi.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
