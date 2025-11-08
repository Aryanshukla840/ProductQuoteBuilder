import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:productquotebuilder/models/quote_model.dart';
import 'package:productquotebuilder/ui_helpers.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: QuotationForm(),
  ));
}

class QuotationForm extends StatefulWidget {
  const QuotationForm({Key? key}) : super(key: key);

  @override
  State<QuotationForm> createState() => _QuotationFormState();
}

class _QuotationFormState extends State<QuotationForm> {
  final TextEditingController clientName = TextEditingController();
  final TextEditingController clientAddress = TextEditingController();
  final TextEditingController clientRef = TextEditingController();

  List<QuoteItem> items = [QuoteItem()];

  bool taxInclusive = false;
  String currencyCode = 'INR';
  String quoteStatus = 'Draft';

  double get subTotal =>
      items.fold(0, (sum, i) => sum + i.totalBeforeTax(taxInclusive));
  double get totalTax =>
      items.fold(0, (sum, i) => sum + i.taxAmount(taxInclusive));
  double get grandTotal => subTotal + (taxInclusive ? 0 : totalTax);

  late NumberFormat fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: AppBar(
          title: const Text(
            'Product Quote Builder',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          elevation: 0,
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) => setState(() => quoteStatus = v),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'Draft', child: Text('Mark as Draft')),
                PopupMenuItem(value: 'Sent', child: Text('Mark as Sent')),
                PopupMenuItem(value: 'Accepted', child: Text('Mark as Accepted')),
              ],
              icon: const Icon(Icons.flag, color: Colors.white),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        onPressed: _saveQuote,
        icon: const Icon(Icons.save, color: Colors.white),
        label: const Text('Save Quote', style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFF3F6FB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 90, 16, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10,),
                  _sectionTitle(context, 'Client Information'),
                  SizedBox(height: 10,),
                  ResponsiveRow(children: [
                    Expanded(
                      child: _inputField('Client Name', controller: clientName),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _inputField('Reference', controller: clientRef),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  _inputField('Client Address',
                      controller: clientAddress, maxLines: 2),

                  const SizedBox(height: 20),
                  _sectionTitle(context, 'Settings'),
                  _settingsRow(),

                  const SizedBox(height: 20),
                  _sectionTitle(context, 'Line Items'),
                  const SizedBox(height: 20),
                  ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero, // removes ListView’s internal spacing
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8), // small custom gap
                        child: _itemCard(item, index),
                      );
                    },
                  ),

                  ElevatedButton.icon(
                    onPressed: () => setState(() => items.add(QuoteItem())),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Line Item'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                    ),
                  ),

                  const Divider(thickness: 1.5, height: 30),
                  SummaryRow(label: 'Subtotal', value: subTotal, fmt: fmt),
                  SummaryRow(label: 'Tax Total', value: totalTax, fmt: fmt),
                  const Divider(thickness: 1),
                  SummaryRow(
                    label: 'Grand Total',
                    value: grandTotal,
                    fmt: fmt,
                    isTotal: true,
                  ),

                  const SizedBox(height: 20),
                  _buildPreview(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _inputField(String label,
      {TextEditingController? controller, int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _settingsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Text('Tax Mode: ', style: TextStyle(fontWeight: FontWeight.w600)),
            ChoiceChip(
              selectedColor: Colors.blue,
              label: const Text('Exclusive'),
              selected: !taxInclusive,
              onSelected: (_) => setState(() => taxInclusive = false),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              selectedColor: Colors.blue,
              label: const Text('Inclusive'),
              selected: taxInclusive,
              onSelected: (_) => setState(() => taxInclusive = true),
            ),
          ],
        ),
        DropdownButton<String>(
          value: currencyCode,
          items: const [
            DropdownMenuItem(value: 'INR', child: Text('₹ INR')),
            DropdownMenuItem(value: 'USD', child: Text('\$ USD')),
            DropdownMenuItem(value: 'EUR', child: Text('€ EUR')),
          ],
          onChanged: (v) {
            setState(() {
              currencyCode = v!;
              fmt = NumberFormat.currency(
                symbol: v == 'INR' ? '₹' : v == 'USD' ? '\$' : '€',
                decimalDigits: 2,
              );
            });
          },
        ),
      ],
    );
  }

  Widget _itemCard(QuoteItem item, int index) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Product / Service',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => item.name = v),
            ),
            const SizedBox(height: 8),
            ResponsiveRow(children: [
              _numField('Qty', item.quantity, (v) => setState(() => item.quantity = double.tryParse(v) ?? 0)),
              _numField('Rate', item.rate, (v) => setState(() => item.rate = double.tryParse(v) ?? 0)),
              _numField('Discount', item.discount, (v) => setState(() => item.discount = double.tryParse(v) ?? 0)),
              _numField('Tax %', item.taxPercent, (v) => setState(() => item.taxPercent = double.tryParse(v) ?? 0)),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Item Total: ${fmt.format(item.totalWithTax(taxInclusive))}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      onPressed: () => setState(() => items.removeAt(index)),
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                    ),

                  ],
                ),
              ),
            ]),

          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    return Card(
      color: Colors.white,
      elevation: 5,
      shadowColor: Colors.blueAccent.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Quote Preview',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Chip(
                label: Text(quoteStatus,
                    style: const TextStyle(color: Colors.white)),
                backgroundColor: quoteStatus == 'Accepted'
                    ? Colors.green
                    : quoteStatus == 'Sent'
                    ? Colors.orange
                    : Colors.grey,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Client: ${clientName.text.isEmpty ? "—" : clientName.text}'),
          Text('Address: ${clientAddress.text.isEmpty ? "—" : clientAddress.text}'),
          Text('Reference: ${clientRef.text.isEmpty ? "—" : clientRef.text}'),
          const SizedBox(height: 10),
          Table(
            border: TableBorder.all(color: Colors.grey.shade300),
            columnWidths: const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(2),
              3: FlexColumnWidth(2),
              4: FlexColumnWidth(2),
              5: FlexColumnWidth(2),
            },
            children: [
              const TableRow(
                decoration: BoxDecoration(color: Color(0xFFE0E0E0)),
                children: [
                  Padding(padding: EdgeInsets.all(8), child: Text('Item', style: TextStyle(fontWeight: FontWeight.bold))),
                  Padding(padding: EdgeInsets.all(8), child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                  Padding(padding: EdgeInsets.all(8), child: Text('Rate', style: TextStyle(fontWeight: FontWeight.bold))),
                  Padding(padding: EdgeInsets.all(8), child: Text('Discount %', style: TextStyle(fontWeight: FontWeight.bold))),
                  Padding(padding: EdgeInsets.all(8), child: Text('Tax %', style: TextStyle(fontWeight: FontWeight.bold))),
                  Padding(padding: EdgeInsets.all(8), child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
              ...items.map((i) => TableRow(children: [
                Padding(padding: const EdgeInsets.all(8), child: Text(i.name)),
                Padding(padding: const EdgeInsets.all(8), child: Text(i.quantity.toString())),
                Padding(padding: const EdgeInsets.all(8), child: Text(fmt.format(i.rate))),
                Padding(padding: const EdgeInsets.all(8), child: Text('${i.discount}%')),
                Padding(padding: const EdgeInsets.all(8), child: Text('${i.taxPercent}%')),
                Padding(padding: const EdgeInsets.all(8), child: Text(fmt.format(i.totalWithTax(taxInclusive)))),
              ])),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Subtotal: ${fmt.format(subTotal)}'),
                Text('Tax: ${fmt.format(totalTax)}'),
                Text('Grand Total: ${fmt.format(grandTotal)}',
                    style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _numField(String label, double value, ValueChanged<String> onChanged) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: TextFormField(
          initialValue: value.toString(),
          keyboardType: TextInputType.number,
          onChanged: onChanged,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
    );
  }

  void _saveQuote() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          'Quote saved (${quoteStatus.toUpperCase()}) for ${clientName.text.isEmpty ? "Unnamed Client" : clientName.text}'),
      backgroundColor: Colors.blueAccent,
    ));
  }
}


