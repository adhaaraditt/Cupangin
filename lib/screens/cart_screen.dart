import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../data/user_session.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_headers.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback? onExploreTap;

  const CartScreen({super.key, this.onExploreTap});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartManager _cartManager = CartManager();
  String _selectedTab = 'All';
  static const List<String> _orderTabs = ['All', 'In Bag', 'Shipment'];

  @override
  void initState() {
    super.initState();
    _cartManager.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    _cartManager.removeListener(_onCartChanged);
    super.dispose();
  }

  void _onCartChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openShipmentTrackerPopup() {
    showCupanginSheetPopup<void>(
      context: context,
      title: 'Live Shipment',
      subtitle: 'Samudra Betta • Live Oxygen Express',
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTimelineStep(
            'Oxygenated & Sealed',
            'Packed in double-layer thermal bag',
            done: true,
          ),
          _buildTimelineStep(
            'In Transit to Hub',
            'Arrived at South Jakarta sorting hub',
            done: true,
          ),
          _buildTimelineStep(
            'Arriving Tomorrow',
            'Estimated delivery to ${UserSession().shippingAddress}',
            done: false,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.of(sheetContext).pop(),
            child: const Text('Close Tracker'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(
    String title,
    String subtitle, {
    required bool done,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: done
                  ? CupanginColors.brandBlue
                  : CupanginColors.surfaceSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              done ? Icons.check_rounded : Icons.schedule_rounded,
              size: 14,
              color: done ? Colors.white : CupanginColors.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: CupanginColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: CupanginColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openCheckoutPopup() {
    showCupanginPopup<void>(
      context: context,
      icon: Icons.lock_rounded,
      title: 'Confirm Checkout',
      message:
          'Express delivery to ${UserSession().shippingAddress} with 100% Live Arrival Guarantee.',
      content: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CupanginColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CupanginColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total Payment',
              style: TextStyle(
                fontSize: 13.5,
                color: CupanginColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              formatRupiah(_cartManager.total),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: CupanginColors.brandBlue,
              ),
            ),
          ],
        ),
      ),
      primaryLabel: 'Pay Now',
      secondaryLabel: 'Cancel',
      onPrimary: () {
        showCupanginPopup<void>(
          context: context,
          icon: Icons.check_circle_rounded,
          iconColor: CupanginColors.aquaTeal,
          iconBackground: CupanginColors.aquaTealTint,
          title: 'Order Placed!',
          message:
              'Your Cupangin breeder has been notified and will prepare oxygenated packaging shortly.',
          primaryLabel: 'Awesome',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _cartManager.items;

    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: CupanginSectionHeader(
              title: 'Orders',
              subtitle:
                  '${items.length} ${items.length == 1 ? 'betta' : 'bettas'} in bag • Live Express',
              secondaryActionIcon: Icons.local_shipping_outlined,
              secondaryActionLabel: 'Track live shipment',
              onSecondaryAction: _openShipmentTrackerPopup,
              primaryActionIcon: Icons.verified_user_outlined,
              primaryActionLabel: 'Live arrival protection',
              onPrimaryAction: () {
                showCupanginPopup<void>(
                  context: context,
                  icon: Icons.verified_user_rounded,
                  title: 'Order Protection',
                  message:
                      'You have ${items.length} ${items.length == 1 ? 'betta' : 'bettas'} in your bag. Every checkout includes oxygen thermal packing and 100% Live Arrival Guarantee.',
                  primaryLabel: 'Got it',
                );
              },
              bottomChild: CupanginFilterPillTray(
                items: _orderTabs,
                selectedItem: _selectedTab,
                dark: true,
                onSelected: (tab) => setState(() => _selectedTab = tab),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 18)),

          if (_selectedTab != 'In Bag')
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: Material(
                  color: CupanginColors.obsidian,
                  borderRadius: BorderRadius.circular(CupanginRadius.lg),
                  child: InkWell(
                    onTap: _openShipmentTrackerPopup,
                    borderRadius: BorderRadius.circular(CupanginRadius.lg),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: CupanginColors.brandBlue,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.local_shipping_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ACTIVE SHIPMENT',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: CupanginColors.textOnDarkMuted,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Samudra Betta • Arriving Tomorrow',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          if (_selectedTab == 'Shipment')
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  CupanginSpacing.bottomNavClearance,
                ),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: CupanginColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(CupanginRadius.lg),
                    border: Border.all(color: CupanginColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Live Tracking Timeline',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: CupanginColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildTimelineStep(
                        'Oxygenated & Sealed',
                        'Packed in double-layer thermal bag',
                        done: true,
                      ),
                      _buildTimelineStep(
                        'In Transit to Hub',
                        'Arrived at South Jakarta sorting hub',
                        done: true,
                      ),
                      _buildTimelineStep(
                        'Arriving Tomorrow',
                        'Estimated delivery to ${UserSession().shippingAddress}',
                        done: false,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: CupanginColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(CupanginRadius.xl),
                      border: Border.all(color: CupanginColors.border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: const BoxDecoration(
                            color: CupanginColors.brandBlueTint,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            size: 32,
                            color: CupanginColors.brandBlue,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Your Cupangin bag is empty',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: CupanginColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Explore verified breeders and add your dream betta to checkout with live arrival protection.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: CupanginColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: widget.onExploreTap,
                          child: const Text('Browse Bettas'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(
                    'Ready to checkout',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: CupanginColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildCartItemCard(items[index]),
                    childCount: items.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    6,
                    16,
                    CupanginSpacing.bottomNavClearance,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildOrderSummaryCard(),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _openCheckoutPopup,
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Checkout with '),
                              CupanginWordmark(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
      ),
    );
  }

  Widget _buildCartItemCard(CartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CupanginRadius.lg),
        border: Border.all(color: CupanginColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 84,
              height: 84,
              child: Image.asset(
                item.fish.imagePath,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.fish.category,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: CupanginColors.brandBlue,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.fish.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: CupanginColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Remove ${item.fish.name}',
                      child: GestureDetector(
                        onTap: () {
                          showCupanginPopup<void>(
                            context: context,
                            icon: Icons.delete_outline_rounded,
                            iconColor: CupanginColors.destructive,
                            iconBackground: CupanginColors.destructiveTint,
                            title: 'Remove item?',
                            message:
                                'Remove ${item.fish.name} from your Cupangin bag?',
                            primaryLabel: 'Remove',
                            secondaryLabel: 'Keep',
                            isPrimaryDestructive: true,
                            onPrimary: () {
                              _cartManager.removeFish(item.fish);
                              showCupanginToastPopup(
                                context,
                                message: '${item.fish.name} removed',
                                icon: Icons.delete_outline_rounded,
                                iconColor: CupanginColors.textOnDarkMuted,
                              );
                            },
                          );
                        },
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(
                            Icons.close_rounded,
                            color: CupanginColors.textMuted,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: CupanginColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(
                          CupanginRadius.pill,
                        ),
                        border: Border.all(color: CupanginColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StepperBtn(
                            icon: Icons.remove_rounded,
                            label: 'Decrease quantity',
                            onTap: () => _cartManager.decrementQuantity(item),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                                color: CupanginColors.textPrimary,
                              ),
                            ),
                          ),
                          _StepperBtn(
                            icon: Icons.add_rounded,
                            label: 'Increase quantity',
                            onTap: () => _cartManager.incrementQuantity(item),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        formatRupiah(item.fish.price),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: CupanginColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: CupanginColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(CupanginRadius.lg),
        border: Border.all(color: CupanginColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: CupanginColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Subtotal',
            value: formatRupiah(_cartManager.subtotal),
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Live Express Shipping',
            value: formatRupiah(_cartManager.shipping),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: CupanginColors.border, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: CupanginColors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  formatRupiah(_cartManager.total),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: CupanginColors.brandBlue,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _StepperBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 16,
            color: CupanginColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              color: CupanginColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: CupanginColors.textPrimary,
          ),
        ),
      ],
    );
  }
}