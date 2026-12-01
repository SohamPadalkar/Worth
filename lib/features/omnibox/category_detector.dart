import '../../core/database/tables.dart';

class CategoryDetector {
  CategoryDetector._();

  static const _expenseKeywords = <String, List<String>>{
    'food': [
      'food',
      'lunch',
      'dinner',
      'breakfast',
      'snack',
      'coffee',
      'tea',
      'chai',
      'pizza',
      'burger',
      'restaurant',
      'zomato',
      'swiggy',
      'canteen',
      'biryani',
      'vada pav',
    ],
    'transport': [
      'train',
      'metro',
      'bus',
      'auto',
      'rickshaw',
      'uber',
      'ola',
      'petrol',
      'diesel',
      'fuel',
      'parking',
      'taxi',
      'toll',
      'commute',
    ],
    'groceries': [
      'groceries',
      'grocery',
      'vegetables',
      'fruits',
      'milk',
      'blinkit',
      'zepto',
      'bigbasket',
    ],
    'shopping': [
      'shopping',
      'clothes',
      'shirt',
      'jeans',
      'shoes',
      'headphones',
      'earphones',
      'amazon',
      'flipkart',
      'myntra',
      'phone',
      'laptop',
    ],
    'education': [
      'college',
      'tuition',
      'course',
      'books',
      'book',
      'stationery',
      'exam',
      'udemy',
      'coursera',
      'fees',
    ],
    'entertainment': [
      'movie',
      'cinema',
      'concert',
      'game',
      'gaming',
      'bowling',
      'theatre',
    ],
    'subscriptions': [
      'subscription',
      'netflix',
      'spotify',
      'chatgpt',
      'prime',
      'youtube premium',
    ],
    'health': [
      'medicine',
      'doctor',
      'hospital',
      'pharmacy',
      'medical',
      'dentist',
      'clinic',
    ],
    'bills': [
      'electricity',
      'recharge',
      'internet',
      'wifi',
      'water bill',
      'gas bill',
      'rent',
    ],
    'personal': ['haircut', 'salon', 'skincare', 'soap', 'shampoo'],
    'travel': ['flight', 'hotel', 'vacation', 'holiday', 'trip'],
    'gifts': ['gift', 'birthday', 'flowers', 'present'],
  };

  static const _incomeKeywords = <String, List<String>>{
    'allowance': ['allowance', 'pocket money', 'pocketmoney'],
    'salary': ['salary', 'stipend', 'paycheck', 'wages'],
    'freelance': ['freelance', 'freelancing', 'client', 'project payment'],
    'refund': ['refund', 'cashback', 'reimbursement'],
    'interest': ['interest'],
    'gift_income': ['gift', 'birthday money'],
  };

  static String? detect(String text, TransactionType type) {
    if (type == TransactionType.transfer) {
      return null;
    }

    final keywords = type == TransactionType.income
        ? _incomeKeywords
        : _expenseKeywords;

    final normalized = text.toLowerCase();

    String? bestCategory;
    var bestScore = 0;

    for (final entry in keywords.entries) {
      var score = 0;

      for (final keyword in entry.value) {
        final pattern = RegExp(
          '\\b${RegExp.escape(keyword)}\\b',
          caseSensitive: false,
        );

        if (pattern.hasMatch(normalized)) {
          score += keyword.split(' ').length;
        }
      }

      if (score > bestScore) {
        bestScore = score;
        bestCategory = entry.key;
      }
    }

    return bestCategory ??
        (type == TransactionType.income ? 'other_income' : 'other_expense');
  }
}
