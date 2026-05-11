class ResourcesLaunchService {
  static String? _pendingCategoryKey;

  static void setPendingCategory(String categoryKey) {
    _pendingCategoryKey = categoryKey;
  }

  static String? consumePendingCategory() {
    final value = _pendingCategoryKey;
    _pendingCategoryKey = null;
    return value;
  }
}
