/// [instant] as Almaty wall time (UTC+5, no DST since 2024), whatever the
/// device's zone: periods and months are counted in Almaty time. The result is
/// for showing and calendar maths only, not an instant.
DateTime almatyTime(DateTime instant) =>
    instant.toUtc().add(const Duration(hours: 5));
