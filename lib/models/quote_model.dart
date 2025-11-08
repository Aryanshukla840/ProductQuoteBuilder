class QuoteItem {
  String name;
  double quantity;
  double rate;
  double discount;
  double taxPercent;

  QuoteItem({
    this.name = '',
    this.quantity = 1,
    this.rate = 0,
    this.discount = 0,
    this.taxPercent = 0,
  });

  double totalBeforeTax(bool taxInclusive) {
    final base = (rate - discount) * quantity;
    return taxInclusive ? base / (1 + (taxPercent / 100)) : base;
  }

  double taxAmount(bool taxInclusive) {
    final beforeTax = totalBeforeTax(taxInclusive);
    return beforeTax * (taxPercent / 100);
  }

  double totalWithTax(bool taxInclusive) {
    final beforeTax = totalBeforeTax(taxInclusive);
    return taxInclusive ? (rate - discount) * quantity : beforeTax + taxAmount(false);
  }
}