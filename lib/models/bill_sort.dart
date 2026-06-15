/// Enum representing sorting options for bill history
enum BillSort {
  /// Sort by date, newest first
  dateNewest,
  
  /// Sort by date, oldest first
  dateOldest,
  
  /// Sort by amount, highest first
  amountHighest,
  
  /// Sort by amount, lowest first
  amountLowest,
}

extension BillSortExtension on BillSort {
  /// Get display name for the sort option
  String get displayName {
    switch (this) {
      case BillSort.dateNewest:
        return 'Date (Newest First)';
      case BillSort.dateOldest:
        return 'Date (Oldest First)';
      case BillSort.amountHighest:
        return 'Amount (Highest First)';
      case BillSort.amountLowest:
        return 'Amount (Lowest First)';
    }
  }
}
