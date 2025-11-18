import 'package:core/src/cache/core/cache_model.dart';
import 'package:core/src/cache/core/cache_operation.dart';
import 'package:hive/hive.dart';

/// Hive database kullanarak cache operasyonları sağlayan implementasyon
/// Bu sınıf, CacheOperation abstract sınıfının Hive ile implementasyonudur
/// Generic type kullanılarak type-safe cache operasyonları sağlar
/// @param T - Cache'de saklanacak model tipi (CacheModel'dan türetilmiş olmalı)
class HiveCacheOperation<T extends CacheModel> extends CacheOperation<T> {
  /// Constructor - Box ismini belirler ama açmaz
  /// Generic type'ın string karşılığını box ismi olarak kullanır
  HiveCacheOperation();

  /// Hive box instance'ı - lazy loading ile açılır
  /// İlk erişimde otomatik olarak açılır
  Box<dynamic>? _box;

  /// Box'ı sync olarak döndüren getter
  /// Box henüz açılmamışsa hata fırlatır
  Box<dynamic> get _safeBox {
    if (_box == null || !_box!.isOpen) {
      throw StateError('Box is not initialized. Call initBox() first.');
    }
    return _box!;
  }

  /// Box'ı async olarak açan metod
  /// Bu metod kullanılmadan önce çağrılmalıdır
  @override
  Future<void> initBox() async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox(T.toString());
    }
  }

  /// Tek bir item'ı Hive box'a ekleyen metod
  /// Item'ın ID'sini key olarak kullanır
  /// @param item - Cache'e eklenecek model objesi
  @override
  void add(T item) {
    _safeBox.put(item.id, item);
  }

  /// Birden fazla item'ı toplu olarak Hive box'a ekleyen metod
  /// Map.fromIterable kullanarak performanslı toplu ekleme sağlar
  /// @param items - Cache'e eklenecek model objelerinin listesi
  @override
  void addAll(List<T> items) {
    final itemMap = <String, T>{};
    for (final item in items) {
      itemMap[item.id] = item;
    }
    _safeBox.putAll(itemMap);
  }

  /// Hive box'daki tüm verileri temizleyen metod
  /// Uygulama reset işlemleri için kullanılır
  @override
  void clear() {
    _safeBox.clear();
  }

  /// ID'ye göre spesifik bir item'ı Hive box'dan getiren metod
  /// @param id - Aranacak item'ın unique ID'si
  /// @return - Bulunan model objesi veya null (bulunamazsa)
  @override
  T? get(String id) {
    return _safeBox.get(id) as T?;
  }

  /// Hive box'daki tüm item'ları döndüren metod
  /// Null değerleri filtreleyerek sadece geçerli objeleri döndürür
  /// @return - Box'daki tüm geçerli model objelerinin listesi
  @override
  List<T> getAll() {
    return _safeBox.values.whereType<T>().toList();
  }
}
