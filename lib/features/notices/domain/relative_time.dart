sealed class RelativeTime {
  const RelativeTime();

  static RelativeTime bucket(
    DateTime published,
    DateTime serverNow,
    Duration serverOffset,
  ) {
    final publishedAtServer = _serverWallTime(published, serverOffset);
    final nowAtServer = _serverWallTime(serverNow, serverOffset);
    final elapsed = nowAtServer.difference(publishedAtServer);

    if (elapsed.isNegative || elapsed.inMinutes < 1) {
      return const JustNow();
    }
    if (elapsed.inMinutes < 60) {
      return MinutesAgo(elapsed.inMinutes);
    }

    final publishedDate = DateTime(
      publishedAtServer.year,
      publishedAtServer.month,
      publishedAtServer.day,
    );
    final nowDate = DateTime(
      nowAtServer.year,
      nowAtServer.month,
      nowAtServer.day,
    );

    if (publishedDate == nowDate) {
      return HoursAgo(elapsed.inHours);
    }

    final calendarDaysEarlier = nowDate.difference(publishedDate).inDays;
    if (calendarDaysEarlier == 1) {
      return const Yesterday();
    }
    if (calendarDaysEarlier >= 2 && calendarDaysEarlier <= 6) {
      return Weekday(publishedAtServer);
    }
    if (calendarDaysEarlier > 6) {
      return Date(publishedAtServer);
    }

    return const JustNow();
  }

  static RelativeTime calculate(
    DateTime published,
    DateTime serverNow,
    Duration serverOffset,
  ) => bucket(published, serverNow, serverOffset);
}

final class JustNow extends RelativeTime {
  const JustNow();

  @override
  bool operator ==(Object other) => other is JustNow;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'JustNow';
}

final class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes);

  final int minutes;

  @override
  bool operator ==(Object other) =>
      other is MinutesAgo && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(MinutesAgo, minutes);

  @override
  String toString() => 'MinutesAgo($minutes)';
}

final class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours);

  final int hours;

  @override
  bool operator ==(Object other) => other is HoursAgo && other.hours == hours;

  @override
  int get hashCode => Object.hash(HoursAgo, hours);

  @override
  String toString() => 'HoursAgo($hours)';
}

final class Yesterday extends RelativeTime {
  const Yesterday();

  @override
  bool operator ==(Object other) => other is Yesterday;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'Yesterday';
}

final class Weekday extends RelativeTime {
  const Weekday(this.date);

  final DateTime date;

  @override
  bool operator ==(Object other) => other is Weekday && other.date == date;

  @override
  int get hashCode => Object.hash(Weekday, date);

  @override
  String toString() => 'Weekday($date)';
}

final class Date extends RelativeTime {
  const Date(this.date);

  final DateTime date;

  @override
  bool operator ==(Object other) => other is Date && other.date == date;

  @override
  int get hashCode => Object.hash(Date, date);

  @override
  String toString() => 'Date($date)';
}

RelativeTime bucket(
  DateTime published,
  DateTime serverNow,
  Duration serverOffset,
) => RelativeTime.bucket(published, serverNow, serverOffset);

DateTime _serverWallTime(DateTime value, Duration serverOffset) {
  final utcValue = value.toUtc();
  return utcValue.add(serverOffset);
}
