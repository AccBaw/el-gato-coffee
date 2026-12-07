enum FreshnessStage {
  resting('Resting'),
  peak('Peak freshness'),
  fresh('Fresh'),
  pastPeak('Past peak freshness');

  final String label;
  const FreshnessStage(this.label);
}

int? roastAgeDays(DateTime? date, DateTime now) {
  if (date == null) return null;
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
  return days < 0 ? null : days;
}

FreshnessStage? freshnessStage(int? days) {
  if (days == null || days < 0) return null;
  if (days < 7) return FreshnessStage.resting;
  if (days <= 30) return FreshnessStage.peak;
  if (days <= 60) return FreshnessStage.fresh;
  return FreshnessStage.pastPeak;
}
