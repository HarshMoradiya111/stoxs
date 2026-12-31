import 'package:flutter/foundation.dart';

/// Live language state read across nav & key labels.
final ValueNotifier<String> appLanguage = ValueNotifier<String>('English');

/// Lightweight 12-language dictionary for Stoxs UI labels.
const supportedLanguages = <(String, String)>[
  ('English', 'English'),
  ('हिन्दी', 'Hindi'),
  ('ગુજરાતી', 'Gujarati'),
  ('मराठी', 'Marathi'),
  ('বাংলা', 'Bengali'),
  ('தமிழ்', 'Tamil'),
  ('తెలుగు', 'Telugu'),
  ('ಕನ್ನಡ', 'Kannada'),
  ('മലയാളം', 'Malayalam'),
  ('ਪੰਜਾਬੀ', 'Punjabi'),
  ('ଓଡ଼ିଆ', 'Odia'),
  ('اردو', 'Urdu'),
];

const _labels = <String, Map<String, String>>{
  'English': {'home': 'Home', 'watchlist': 'Watchlist', 'portfolio': 'Portfolio', 'news': 'News', 'more': 'More'},
  'Hindi': {'home': 'होम', 'watchlist': 'वॉचलिस्ट', 'portfolio': 'पोर्टफोलियो', 'news': 'समाचार', 'more': 'अधिक'},
  'Gujarati': {'home': 'હોમ', 'watchlist': 'વોચલિસ્ટ', 'portfolio': 'પોર્ટફોલિયો', 'news': 'સમાચાર', 'more': 'વધુ'},
  'Marathi': {'home': 'होम', 'watchlist': 'वॉचलिस्ट', 'portfolio': 'पोर्टफोलिओ', 'news': 'बातम्या', 'more': 'अधिक'},
  'Bengali': {'home': 'হোম', 'watchlist': 'ওয়াচলিস্ট', 'portfolio': 'পোর্টফোলিও', 'news': 'সংবাদ', 'more': 'আরও'},
  'Tamil': {'home': 'முகப்பு', 'watchlist': 'கண்காணிப்பு', 'portfolio': 'போர்ட்ஃபோலியோ', 'news': 'செய்திகள்', 'more': 'மேலும்'},
  'Telugu': {'home': 'హోమ్', 'watchlist': 'వాచ్‌లిస్ట్', 'portfolio': 'పోర్ట్‌ఫోలియో', 'news': 'వార్తలు', 'more': 'మరిన్ని'},
  'Kannada': {'home': 'ಮುಖಪುಟ', 'watchlist': 'ವಾಚ್‌ಲಿಸ್ಟ್', 'portfolio': 'ಪೋರ್ಟ್‌ಫೋಲಿಯೊ', 'news': 'ಸುದ್ದಿ', 'more': 'ಇನ್ನಷ್ಟು'},
  'Malayalam': {'home': 'ഹോം', 'watchlist': 'വാച്ച്‌ലിസ്റ്റ്', 'portfolio': 'പോർട്ട്‌ഫോളിയോ', 'news': 'വാർത്തകൾ', 'more': 'കൂടുതൽ'},
  'Punjabi': {'home': 'ਹੋਮ', 'watchlist': 'ਵਾਚਲਿਸਟ', 'portfolio': 'ਪੋਰਟਫੋਲੀਓ', 'news': 'ਖ਼ਬਰਾਂ', 'more': 'ਹੋਰ'},
  'Odia': {'home': 'ହୋମ୍', 'watchlist': 'ୱାଚ୍‌ଲିଷ୍ଟ', 'portfolio': 'ପୋର୍ଟଫୋଲିଓ', 'news': 'ଖବର', 'more': 'ଅଧିକ'},
  'Urdu': {'home': 'ہوم', 'watchlist': 'واچ لسٹ', 'portfolio': 'پورٹ فولیو', 'news': 'خبریں', 'more': 'مزید'},
};

String tr(String language, String key) => _labels[language]?[key] ?? _labels['English']![key] ?? key;
