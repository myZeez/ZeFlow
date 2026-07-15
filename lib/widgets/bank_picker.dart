import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/text_styles.dart';

class IndonesianBank {
  const IndonesianBank({
    required this.name,
    required this.domain,
    required this.code,
    required this.color,
  });

  final String name;
  final String domain;
  final String code;
  final Color color;

  String get logoUrl => 'https://logo.clearbit.com/$domain';
}

const List<IndonesianBank> kIndonesianBanks = [
  IndonesianBank(
    name: 'Bank BRI',
    domain: 'bri.co.id',
    code: 'BRI',
    color: Color(0xFF003F8A),
  ),
  IndonesianBank(
    name: 'Bank BCA',
    domain: 'bca.co.id',
    code: 'BCA',
    color: Color(0xFF006CB7),
  ),
  IndonesianBank(
    name: 'Bank BNI',
    domain: 'bni.co.id',
    code: 'BNI',
    color: Color(0xFFF68B1F),
  ),
  IndonesianBank(
    name: 'Bank Mandiri',
    domain: 'bankmandiri.co.id',
    code: 'MDR',
    color: Color(0xFF003D79),
  ),
  IndonesianBank(
    name: 'Bank BSI',
    domain: 'bankbsi.co.id',
    code: 'BSI',
    color: Color(0xFF006B35),
  ),
  IndonesianBank(
    name: 'Bank BTN',
    domain: 'btn.co.id',
    code: 'BTN',
    color: Color(0xFF0066AE),
  ),
  IndonesianBank(
    name: 'CIMB Niaga',
    domain: 'cimbniaga.co.id',
    code: 'CIMB',
    color: Color(0xFFD71920),
  ),
  IndonesianBank(
    name: 'Bank Danamon',
    domain: 'danamon.co.id',
    code: 'DAN',
    color: Color(0xFFEE1B24),
  ),
  IndonesianBank(
    name: 'Bank Permata',
    domain: 'permatabank.co.id',
    code: 'PMT',
    color: Color(0xFFE84E0F),
  ),
  IndonesianBank(
    name: 'Bank Mega',
    domain: 'bankmega.co.id',
    code: 'MEGA',
    color: Color(0xFF005BAA),
  ),
  IndonesianBank(
    name: 'Bank OCBC',
    domain: 'ocbc.id',
    code: 'OCBC',
    color: Color(0xFFD41531),
  ),
  IndonesianBank(
    name: 'Maybank',
    domain: 'maybank.co.id',
    code: 'MAY',
    color: Color(0xFFE0A800),
  ),
  IndonesianBank(
    name: 'Bank Jago',
    domain: 'jago.com',
    code: 'JAGO',
    color: Color(0xFF00B14F),
  ),
  IndonesianBank(
    name: 'Jenius',
    domain: 'jenius.com',
    code: 'JNS',
    color: Color(0xFF00A651),
  ),
  IndonesianBank(
    name: 'SeaBank',
    domain: 'seabank.co.id',
    code: 'SEA',
    color: Color(0xFF2B4EFF),
  ),
  IndonesianBank(
    name: 'GoPay',
    domain: 'gopay.co.id',
    code: 'GO',
    color: Color(0xFF00AED6),
  ),
  IndonesianBank(
    name: 'OVO',
    domain: 'ovo.id',
    code: 'OVO',
    color: Color(0xFF4C3494),
  ),
  IndonesianBank(
    name: 'Dana',
    domain: 'dana.id',
    code: 'DANA',
    color: Color(0xFF108EE9),
  ),
  IndonesianBank(
    name: 'ShopeePay',
    domain: 'shopee.co.id',
    code: 'SPay',
    color: Color(0xFFEE4D2D),
  ),
  IndonesianBank(
    name: 'LinkAja',
    domain: 'linkaja.id',
    code: 'LINK',
    color: Color(0xFFE82529),
  ),
];

IndonesianBank? bankByName(String name) {
  final lower = name.trim().toLowerCase();
  try {
    return kIndonesianBanks.firstWhere((b) => b.name.toLowerCase() == lower);
  } catch (_) {
    return null;
  }
}

Widget bankLogoWidget(IndonesianBank bank, {double size = 44}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.22),
    child: Image.network(
      bank.logoUrl,
      width: size,
      height: size,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _BrandFallback(bank: bank, size: size);
      },
      errorBuilder: (_, _, _) => _BrandFallback(bank: bank, size: size),
    ),
  );
}

class _BrandFallback extends StatelessWidget {
  const _BrandFallback({required this.bank, required this.size});
  final IndonesianBank bank;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bank.color,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      alignment: Alignment.center,
      child: Text(
        bank.code,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.26,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

Future<String?> showBankPickerSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _BankPickerSheet(),
  );
}

class _BankPickerSheet extends StatefulWidget {
  const _BankPickerSheet();

  @override
  State<_BankPickerSheet> createState() => _BankPickerSheetState();
}

class _BankPickerSheetState extends State<_BankPickerSheet> {
  final _customController = TextEditingController();
  String _query = '';

  List<IndonesianBank> get _filtered {
    if (_query.isEmpty) return kIndonesianBanks;
    final q = _query.toLowerCase();
    return kIndonesianBanks
        .where(
          (b) =>
              b.name.toLowerCase().contains(q) ||
              b.code.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      maxChildSize: 0.94,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollCtrl) {
        final bottom = MediaQuery.viewInsetsOf(context).bottom;
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0B1020),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Pilih Bank atau Dompet', style: AppText.section),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  autocorrect: false,
                  enableSuggestions: false,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'Cari bank...',
                    hintStyle: const TextStyle(
                      color: Colors.white38,
                      fontSize: 15,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Colors.white38,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.green),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.82,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: _filtered.length,
                  itemBuilder: (context, i) {
                    final bank = _filtered[i];
                    return _BankTile(
                      bank: bank,
                      onTap: () => Navigator.of(context).pop(bank.name),
                    );
                  },
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + bottom),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customController,
                        autocorrect: false,
                        enableSuggestions: false,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Nama dompet lain...',
                          hintStyle: const TextStyle(
                            color: Colors.white38,
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.06),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.green,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        final name = _customController.text.trim();
                        if (name.isNotEmpty) Navigator.of(context).pop(name);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BankTile extends StatelessWidget {
  const _BankTile({required this.bank, required this.onTap});
  final IndonesianBank bank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            bankLogoWidget(bank, size: 48),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                bank.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
