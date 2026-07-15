import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/text_styles.dart';
import '../models/ui_models.dart';
import '../utils/formatters.dart';
import '../widgets/bank_picker.dart';
import '../widgets/common_widgets.dart';
import '../widgets/profile_cluster.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onComplete});

  final ValueChanged<OnboardingResult> onComplete;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  String _selectedWallet = 'Bank BRI';
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _balanceController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 32, 26, 30),
              child: Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (value) => setState(() => _page = value),
                      children: [
                        _WelcomeStep(onNext: _next),
                        _PersonalStep(
                          nameController: _nameController,
                          selectedWallet: _selectedWallet,
                          onWalletChanged: (v) =>
                              setState(() => _selectedWallet = v),
                          balanceController: _balanceController,
                          budgetController: _budgetController,
                          onComplete: _finish,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _PageDot(active: _page == 0),
                      const SizedBox(width: 8),
                      _PageDot(active: _page == 1),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _next() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _finish() {
    final initialBalance = parseRupiah(_balanceController.text);
    final budgetInput = parseRupiah(_budgetController.text);
    widget.onComplete(
      OnboardingResult(
        name: _nameController.text,
        wallet: _selectedWallet,
        initialBalance: initialBalance,
        budget: budgetInput == 0 ? initialBalance : budgetInput,
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        const ProfileCluster(size: 160),
        const SizedBox(height: 34),
        const Text('Selamat datang di ZeFlow', style: AppText.onboardingHero),
        const SizedBox(height: 14),
        Text(
          'Atur saldo, budget, cash, dan riwayat pengeluaranmu langsung di smartphone.',
          style: AppText.onboardingBody,
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: ActionButton(
            text: 'Mulai',
            background: AppColors.green,
            foreground: Colors.white,
            onPressed: onNext,
          ),
        ),
      ],
    );
  }
}

class _PersonalStep extends StatelessWidget {
  const _PersonalStep({
    required this.nameController,
    required this.selectedWallet,
    required this.onWalletChanged,
    required this.balanceController,
    required this.budgetController,
    required this.onComplete,
  });

  final TextEditingController nameController;
  final String selectedWallet;
  final ValueChanged<String> onWalletChanged;
  final TextEditingController balanceController;
  final TextEditingController budgetController;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 34),
          const Center(child: ProfileCluster(size: 180)),
          const SizedBox(height: 42),
          const Text('Personalisasi', style: AppText.onboardingHeroSmall),
          const SizedBox(height: 18),
          Text('Nama', style: AppText.section),
          const SizedBox(height: 10),
          ZeflowInput(controller: nameController, hintText: 'Zeez'),
          const SizedBox(height: 20),
          Text('Wallet Utama', style: AppText.section),
          const SizedBox(height: 10),
          _WalletPickerTile(
            selectedWallet: selectedWallet,
            onWalletChanged: onWalletChanged,
          ),
          const SizedBox(height: 20),
          Text('Saldo Awal', style: AppText.section),
          const SizedBox(height: 10),
          ZeflowInput(
            controller: balanceController,
            keyboardType: TextInputType.number,
            hintText: 'Rp0',
          ),
          const SizedBox(height: 20),
          Text('Budget Bulan Ini', style: AppText.section),
          const SizedBox(height: 10),
          ZeflowInput(
            controller: budgetController,
            keyboardType: TextInputType.number,
            hintText: 'Ikuti saldo awal jika kosong',
          ),
          const SizedBox(height: 34),
          SizedBox(
            width: double.infinity,
            child: ActionButton(
              text: 'Masuk ZeFlow',
              background: AppColors.green,
              foreground: Colors.white,
              onPressed: onComplete,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletPickerTile extends StatelessWidget {
  const _WalletPickerTile({
    required this.selectedWallet,
    required this.onWalletChanged,
  });

  final String selectedWallet;
  final ValueChanged<String> onWalletChanged;

  @override
  Widget build(BuildContext context) {
    final bank = bankByName(selectedWallet);
    return GestureDetector(
      onTap: () async {
        final result = await showBankPickerSheet(context);
        if (result != null) onWalletChanged(result);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.stroke),
        ),
        child: Row(
          children: [
            if (bank != null) ...[
              bankLogoWidget(bank, size: 36),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                selectedWallet,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white38,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _PageDot extends StatelessWidget {
  const _PageDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: active ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? AppColors.green : Colors.white24,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
