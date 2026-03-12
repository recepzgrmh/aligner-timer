/// Helper extension methods for [Duration]
extension DurationExtensions on Duration {
  /// Short formatted string (e.g., "2sa 30dk" or "45dk")
  String get formatted {
    final hours = inHours;
    final minutes = inMinutes.remainder(60);
    
    if (hours > 0) {
      return '${hours}sa ${minutes}dk';
    }
    return '${minutes}dk';
  }

  /// Long formatted string (e.g., "2 saat 30 dakika" or "45 dakika")
  String get formattedLong {
    final hours = inHours;
    final minutes = inMinutes.remainder(60);
    
    if (hours > 0 && minutes > 0) {
      return '$hours saat $minutes dakika';
    } else if (hours > 0) {
      return '$hours saat';
    }
    return '$minutes dakika';
  }

  /// Digital clock format (e.g., "02:30:45")
  String get formattedDigital {
    final hours = inHours.toString().padLeft(2, '0');
    final minutes = inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Format as H:M (e.g., "22:00")
  String get formattedHm {
    final hours = inHours.toString().padLeft(2, '0');
    final minutes = inMinutes.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes';
  }
}

/// Helper extension methods for [DateTime]
extension DateTimeExtensions on DateTime {
  /// Date key in YYYY-MM-DD format for storage indexing
  String get dateKey {
    return '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }

  /// Date key from components for parsing stored keys
  static String dateKeyFrom(int year, int month, int day) {
    return '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }

  /// Turkish formatted date (e.g., "15 Mart 2024")
  String get formattedTurkish {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return '$day ${months[month - 1]} $year';
  }

  /// Short formatted date (e.g., "15.03.2024")
  String get formattedShort {
    return '${day.toString().padLeft(2, '0')}.${month.toString().padLeft(2, '0')}.$year';
  }

  /// Turkish weekday abbreviation (e.g., "Pzt")
  String get weekdayTurkish {
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return days[weekday - 1];
  }

  /// Check if this date is today (local time)
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if this date is yesterday (local time)
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// Get start of day (00:00:00.000)
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// Get end of day (23:59:59.999)
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59, 999);
  }

  /// Parse a dateKey string back to DateTime (at start of day)
  static DateTime fromDateKey(String dateKey) {
    final parts = dateKey.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid dateKey format: $dateKey');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Returns true if this is on a different local day than [other]
  bool isDifferentDay(DateTime other) {
    return year != other.year || month != other.month || day != other.day;
  }

  /// Returns the number of days between this and [other] (inclusive of partial days)
  int daysUntil(DateTime other) {
    final thisStart = startOfDay;
    final otherStart = other.startOfDay;
    return otherStart.difference(thisStart).inDays;
  }
}

extension IntExtensions on int {
  String get padTwo => toString().padLeft(2, '0');
}
