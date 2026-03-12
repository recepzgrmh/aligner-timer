extension DurationExtensions on Duration {
  String get formatted {
    final hours = inHours;
    final minutes = inMinutes.remainder(60);
    
    if (hours > 0) {
      return '${hours}sa ${minutes}dk';
    }
    return '${minutes}dk';
  }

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

  String get formattedDigital {
    final hours = inHours.toString().padLeft(2, '0');
    final minutes = inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}

extension DateTimeExtensions on DateTime {
  String get dateKey {
    return '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }

  String get formattedTurkish {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return '$day ${months[month - 1]} $year';
  }

  String get formattedShort {
    return '${day.toString().padLeft(2, '0')}.${month.toString().padLeft(2, '0')}.$year';
  }

  String get weekdayTurkish {
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return days[weekday - 1];
  }

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  DateTime get startOfDay {
    return DateTime(year, month, day);
  }
}

extension IntExtensions on int {
  String get padTwo => toString().padLeft(2, '0');
}
