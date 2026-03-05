import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '../models/payment_card_model.dart';
import '../services/database_service.dart';
import '../widgets/app_colors.dart';
import 'payment_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final double totalAmount;
  const CheckoutScreen({super.key, required this.totalAmount});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _holderController = TextEditingController();
  final currencyFormat = NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

  final cardMask = MaskTextInputFormatter(mask: '#### #### #### ####', filter: {"#": RegExp(r'[0-9]')});
  final dateMask = MaskTextInputFormatter(mask: '##/##', filter: {"#": RegExp(r'[0-9]')});

  void _showSavedCards() async {
    final db = await DatabaseService.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('cards');
    List<PaymentCard> savedCards = maps.map((m) => PaymentCard.fromMap(m)).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.5,
          child: Column(
            children: [
              Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              const Text("Saved Payment Cards", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Expanded(
                child: savedCards.isEmpty 
                  ? const Center(child: Text("No saved cards found"))
                  : ListView.builder(
                      itemCount: savedCards.length,
                      itemBuilder: (context, i) => ListTile(
                        leading: const Icon(Icons.credit_card, color: AppColors.primaryBlue),
                        title: Text(savedCards[i].cardHolder),
                        subtitle: Text('**** ${savedCards[i].cardNumber.split(' ').last}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () async {
                            await db.delete('cards', where: 'cardNumber = ?', whereArgs: [savedCards[i].cardNumber]);
                            setModalState(() {
                              savedCards.removeAt(i);
                            });
                          },
                        ),
                        onTap: () {
                          setState(() {
                            _numberController.text = savedCards[i].cardNumber;
                            _expiryController.text = savedCards[i].expiryDate;
                            _cvvController.text = savedCards[i].cvv;
                            _holderController.text = savedCards[i].cardHolder;
                          });
                          Navigator.pop(context);
                        },
                      ),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveAndProceed() async {
    if (_numberController.text.isEmpty) return;

    final newCard = PaymentCard(
      cardNumber: _numberController.text,
      expiryDate: _expiryController.text,
      cvv: _cvvController.text,
      cardHolder: _holderController.text,
    );

    await DatabaseService.instance.saveCard(newCard);
    
    if (mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentConfirmationScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: const Text('Checkout', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.history, color: AppColors.primaryBlue), onPressed: _showSavedCards),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Total amount", style: TextStyle(color: Colors.grey)),
            Text(currencyFormat.format(widget.totalAmount), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
            const SizedBox(height: 20),
            
            ActionChip(
              avatar: const Icon(Icons.sd_card_rounded, size: 18),
              label: const Text("Use a saved card"),
              onPressed: _showSavedCards,
            ),
            
            const SizedBox(height: 25),
            _buildInputField("Card Number", _numberController, "xxxx xxxx xxxx xxxx", isCard: true, formatter: cardMask),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(child: _buildInputField("Expiry Date", _expiryController, "MM/YY", formatter: dateMask)),
                const SizedBox(width: 15),
                Expanded(child: _buildInputField("CVV", _cvvController, "***")),
              ],
            ),
            const SizedBox(height: 15),
            _buildInputField("Card Holder Name", _holderController, "Full name as shown on card"),
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveAndProceed,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                child: const Text("Pay Now", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String hint, {bool isCard = false, MaskTextInputFormatter? formatter}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          inputFormatters: formatter != null ? [formatter] : [],
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            prefixIcon: isCard ? const Icon(Icons.credit_card, color: Colors.orange) : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}