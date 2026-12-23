// مقدم خدمة العملات
import 'package:flutter/foundation.dart';
import '../models/index.dart';
import '../utils/constants.dart';

class CurrencyProvider extends ChangeNotifier {
  // أسعار الصرف (يمكن تحديثها من API خارجي)
  final Map<String, double> _exchangeRates = {
    AppConstants.currencyUSD: 1.0,
    AppConstants.currencyIQD: 1310.0, // سعر تقريبي: 1 دولار = 1310 دينار عراقي
  };
  
  DateTime? _lastUpdated;
  bool _isLoading = false;

  Map<String, double> get exchangeRates => Map.unmodifiable(_exchangeRates);
  DateTime? get lastUpdated => _lastUpdated;
  bool get isLoading => _isLoading;

  // الحصول على سعر صرف
  double getRate(String fromCurrency, String toCurrency) {
    if (fromCurrency == toCurrency) return 1.0;
    
    final fromRate = _exchangeRates[fromCurrency] ?? 1.0;
    final toRate = _exchangeRates[toCurrency] ?? 1.0;
    
    return toRate / fromRate;
  }

  // تحويل مبلغ من عملة إلى أخرى
  double convert(double amount, String fromCurrency, String toCurrency) {
    if (fromCurrency == toCurrency) return amount;
    return amount * getRate(fromCurrency, toCurrency);
  }

  // تحميل أسعار الصرف (يمكن الاتصال بـ API حقيقي)
  Future<void> loadCurrencies() async {
    _isLoading = true;
    notifyListeners();

    try {
      // هنا يمكن إضافة استدعاء API حقيقي لجلب أسعار الصرف المحدثة
      // مثلاً: await _fetchFromAPI();
      
      // حالياً نستخدم الأسعار الثابتة
      _lastUpdated = DateTime.now();
    } catch (e) {
      print('Error loading exchange rates: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // تحديث سعر صرف يدوياً
  void updateRate(String currency, double rate) {
    _exchangeRates[currency] = rate;
    _lastUpdated = DateTime.now();
    notifyListeners();
  }

  // تحديث أسعار متعددة
  void updateRates(Map<String, double> rates) {
    _exchangeRates.addAll(rates);
    _lastUpdated = DateTime.now();
    notifyListeners();
  }

  // تنسيق المبلغ مع رمز العملة
  String formatAmount(double amount, String currency, {bool showSymbol = true}) {
    final decimals = AppConstants.currencyDecimals[currency] ?? 2;
    final symbol = showSymbol ? (AppConstants.currencySymbols[currency] ?? '') : '';
    final formatter = NumberFormat('#,##0.${'0' * decimals}', 'ar');
    final formatted = formatter.format(amount);
    return showSymbol ? '$formatted $symbol' : formatted;
  }

  // الحصول على اسم العملة بالعربية
  String getCurrencyName(String currency) {
    return AppConstants.currencyNames[currency] ?? currency;
  }

  // الحصول على رمز العملة
  String getCurrencySymbol(String currency) {
    return AppConstants.currencySymbols[currency] ?? '';
  }

  // الحصول على عدد المنازل العشرية
  int getCurrencyDecimals(String currency) {
    return AppConstants.currencyDecimals[currency] ?? 2;
  }

  // التحقق إذا كانت العملة مدعومة
  bool isSupported(String currency) {
    return AppConstants.supportedCurrencies.contains(currency);
  }

  // الحصول على قائمة العملات المدعومة
  List<String> getSupportedCurrencies() {
    return List.from(AppConstants.supportedCurrencies);
  }
}