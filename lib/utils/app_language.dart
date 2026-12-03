import 'package:flutter/material.dart';

class AppLanguage {
  static final ValueNotifier<String> currentLang = ValueNotifier<String>('tr');

  static bool get isTr => currentLang.value == 'tr';

  static void toggleLanguage() {
    currentLang.value = isTr ? 'en' : 'tr';
  }

  static final Map<String, Map<String, String>> _texts = {
    'tr': {
      'app_title': 'Kampüs Takas',
      'login_subtitle':
          'Sadece .edu.tr uzantılı öğrenci hesaplarıyla güvenli takas',
      'student_email': 'Öğrenci E-postası (.edu.tr)',
      'password': 'Şifre',
      'login_btn': 'Giriş Yap',
      'no_account': 'Hesabın yok mu? Öğrenci Kaydı Oluştur',
      'search_hint': 'Kitap, eşya veya üniversite ara...',
      'add_item': 'İlan Ekle',
      'profile_offers': 'Profilim & Teklifler',
      'admin_panel': 'Yönetim Paneli',
      'logout': 'Çıkış Yap',
      'no_items': 'Henüz bu kriterde ilan yok.\nİlk ilanı sen ekleyebilirsin!',
      'swap': 'Takas',
      'second_hand': 'İkinci El',
      'gift': 'Hediye',
      'send_offer': 'Teklif Gönder',
      'incoming_offers': 'İlanlarıma Gelen Teklifler',
      'accept': 'Kabul Et',
      'reject': 'Reddet',
      'users_tab': 'Kullanıcılar',
      'items_tab': 'Tüm İlanlar',
      'role_admin': 'Yönetici',
      'role_student': 'Öğrenci',
      'delete_item_confirm': 'İlanı yayından kaldır',
      'make_admin': 'Yönetici Yap',
      'make_student': 'Öğrenci Yap',
    },
    'en': {
      'app_title': 'Campus Swap',
      'login_subtitle':
          'Safe campus exchange exclusively for .edu.tr student accounts',
      'student_email': 'Student Email (.edu.tr)',
      'password': 'Password',
      'login_btn': 'Sign In',
      'no_account': 'Don\'t have an account? Create Student Account',
      'search_hint': 'Search books, items, or university...',
      'add_item': 'Post Item',
      'profile_offers': 'Profile & Offers',
      'admin_panel': 'Admin Panel',
      'logout': 'Sign Out',
      'no_items': 'No items found for this filter.\nBe the first to post one!',
      'swap': 'Swap',
      'second_hand': 'Second Hand',
      'gift': 'Free / Gift',
      'send_offer': 'Send Offer',
      'incoming_offers': 'Incoming Offers',
      'accept': 'Accept',
      'reject': 'Reject',
      'users_tab': 'Users',
      'items_tab': 'All Listings',
      'role_admin': 'Admin',
      'role_student': 'Student',
      'delete_item_confirm': 'Remove listing',
      'make_admin': 'Set as Admin',
      'make_student': 'Set as Student',
    },
  };

  static String t(String key) {
    return _texts[currentLang.value]?[key] ?? key;
  }

  static String translateListingType(String trType) {
    if (isTr) return trType;
    switch (trType) {
      case 'Takas':
        return 'Swap';
      case 'İkinci El':
        return 'Second Hand';
      default:
        return 'Free / Gift';
    }
  }

  static String translateCategory(String trCat) {
    if (isTr) return trCat;
    const map = {
      'Tümü': 'All',
      'Ders Kitabı & Not': 'Books & Notes',
      'Elektronik': 'Electronics',
      'Ev & Yurt Eşyası': 'Dorm & Home',
      'Giyim & Aksesuar': 'Clothing',
      'Kırtasiye & Çizim': 'Stationery',
      'Hobi & Spor': 'Hobby & Sports',
      'Diğer': 'Other',
    };
    return map[trCat] ?? trCat;
  }
}
