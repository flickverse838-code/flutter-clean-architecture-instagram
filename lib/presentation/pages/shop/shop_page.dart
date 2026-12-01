import 'package:flutter/material.dart';
import 'package:stalkbook/core/resources/color_manager.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final TextEditingController _phoneController = TextEditingController();
  bool _showVerifiedPlans = true;
  int _selectedVerifiedPlan = 0;
  int _selectedBoost = 0;

  static const List<_VerifiedPlan> _verifiedPlans = [
    _VerifiedPlan(
      name: 'Standard',
      price: '1,500',
      badgeColor: ColorManager.primaryGreen,
      features: ['Green verified badge'],
    ),
    _VerifiedPlan(
      name: 'Pro',
      price: '6,000',
      badgeColor: ColorManager.white,
      features: [
        'White verified badge',
        '1 free boost',
        'Priority in search',
      ],
    ),
    _VerifiedPlan(
      name: 'Max',
      price: '15,000',
      badgeColor: Color(0xFFFFD700),
      features: [
        'Golden verified badge',
        '5 free boosts',
        'Top in search',
        'Priority support',
      ],
    ),
  ];

  static const List<_BoostOption> _boostOptions = [
    _BoostOption(duration: '1 Day', price: '100'),
    _BoostOption(duration: '1.5 Days', price: '200'),
    _BoostOption(duration: '2 Days', price: '500'),
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'StalkBook Shop',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Stand out and reach more people on StalkBook.',
                    style: TextStyle(color: Colors.white.withValues(alpha: .7)),
                  ),
                  const SizedBox(height: 28),
                  _buildSectionSelector(),
                  const SizedBox(height: 24),
                  if (_showVerifiedPlans)
                    _buildVerifiedPlans()
                  else
                    _buildBoostOptions(),
                  const SizedBox(height: 24),
                  _buildPaymentPanel(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ColorManager.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ColorManager.darkGray),
      ),
      child: Row(
        children: [
          _sectionButton('Verified', selected: _showVerifiedPlans, onPressed: () {
            setState(() => _showVerifiedPlans = true);
          }),
          _sectionButton('Boost Post',
              selected: !_showVerifiedPlans,
              onPressed: () {
                setState(() => _showVerifiedPlans = false);
              }),
        ],
      ),
    );
  }

  Widget _sectionButton(
    String label, {
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor:
              selected ? ColorManager.primaryGreen : Colors.transparent,
          foregroundColor: selected ? ColorManager.black : ColorManager.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildVerifiedPlans() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = List<Widget>.generate(
          _verifiedPlans.length,
          (index) => _buildVerifiedCard(index),
        );
        if (constraints.maxWidth < 700) {
          return Column(
            children: [
              for (var index = 0; index < cards.length; index++) ...[
                cards[index],
                if (index != cards.length - 1) const SizedBox(height: 14),
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < cards.length; index++) ...[
              Expanded(child: cards[index]),
              if (index != cards.length - 1) const SizedBox(width: 14),
            ],
          ],
        );
      },
    );
  }

  Widget _buildVerifiedCard(int index) {
    final plan = _verifiedPlans[index];
    final selected = _selectedVerifiedPlan == index;
    return _ShopCard(
      selected: selected,
      onTap: () => setState(() => _selectedVerifiedPlan = index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified, color: plan.badgeColor, size: 26),
              const SizedBox(width: 8),
              Text(
                plan.name,
                style: const TextStyle(
                  color: ColorManager.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (selected)
                const Icon(Icons.check_circle,
                    color: ColorManager.primaryGreen, size: 20),
            ],
          ),
          const SizedBox(height: 18),
          _price(plan.price, '/ month'),
          const SizedBox(height: 18),
          for (final feature in plan.features) ...[
            _featureRow(feature),
            const SizedBox(height: 10),
          ],
          const Spacer(),
          _selectLabel(selected),
        ],
      ),
    );
  }

  Widget _buildBoostOptions() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = List<Widget>.generate(
          _boostOptions.length,
          (index) => _buildBoostCard(index),
        );
        if (constraints.maxWidth < 700) {
          return Column(
            children: [
              for (var index = 0; index < cards.length; index++) ...[
                cards[index],
                if (index != cards.length - 1) const SizedBox(height: 14),
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < cards.length; index++) ...[
              Expanded(child: cards[index]),
              if (index != cards.length - 1) const SizedBox(width: 14),
            ],
          ],
        );
      },
    );
  }

  Widget _buildBoostCard(int index) {
    final option = _boostOptions[index];
    final selected = _selectedBoost == index;
    return _ShopCard(
      selected: selected,
      onTap: () => setState(() => _selectedBoost = index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rocket_launch,
                  color: ColorManager.primaryGreen, size: 25),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  option.duration,
                  style: const TextStyle(
                    color: ColorManager.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle,
                    color: ColorManager.primaryGreen, size: 20),
            ],
          ),
          const SizedBox(height: 18),
          _price(option.price, 'one-time'),
          const SizedBox(height: 12),
          Text(
            'Promote your post for ${option.duration}.',
            style: TextStyle(color: ColorManager.grey),
          ),
          const Spacer(),
          _selectLabel(selected),
        ],
      ),
    );
  }

  Widget _buildPaymentPanel() {
    final purchaseName = _showVerifiedPlans
        ? _verifiedPlans[_selectedVerifiedPlan].name
        : '${_boostOptions[_selectedBoost].duration} boost';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorManager.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorManager.darkGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pay for $purchaseName',
            style: const TextStyle(
              color: ColorManager.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter your M-Pesa number to continue.',
            style: TextStyle(color: ColorManager.grey),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(color: ColorManager.white),
            decoration: InputDecoration(
              hintText: 'e.g. 0712 345 678',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: .45)),
              prefixIcon: const Icon(Icons.phone_android,
                  color: ColorManager.primaryGreen),
              filled: true,
              fillColor: ColorManager.black,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: ColorManager.darkGray),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: ColorManager.primaryGreen),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _showPaymentComingSoon,
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.primaryGreen,
                foregroundColor: ColorManager.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Pay with M-Pesa',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'M-Pesa payments are not active yet.',
              style: TextStyle(color: ColorManager.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('M-Pesa payments are coming soon.')),
    );
  }

  Widget _price(String amount, String period) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'KSh $amount',
          style: const TextStyle(
            color: ColorManager.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 6),
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Text(period, style: const TextStyle(color: ColorManager.grey)),
        ),
      ],
    );
  }

  Widget _featureRow(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check, color: ColorManager.primaryGreen, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(color: ColorManager.white)),
        ),
      ],
    );
  }

  Widget _selectLabel(bool selected) {
    return Text(
      selected ? 'Selected' : 'Select option',
      style: TextStyle(
        color: selected ? ColorManager.primaryGreen : ColorManager.grey,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const _ShopCard({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 280,
      child: Material(
        color: ColorManager.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? ColorManager.primaryGreen
                    : ColorManager.darkGray,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _VerifiedPlan {
  final String name;
  final String price;
  final Color badgeColor;
  final List<String> features;

  const _VerifiedPlan({
    required this.name,
    required this.price,
    required this.badgeColor,
    required this.features,
  });
}

class _BoostOption {
  final String duration;
  final String price;

  const _BoostOption({required this.duration, required this.price});
}
