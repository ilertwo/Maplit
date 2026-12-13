const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatShort(DateTime d) =>
    '${_months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}';

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

String updatedAgo(DateTime d) {
  final days = DateTime.now().difference(d).inDays;
  if (days <= 0) return 'Updated today';
  if (days == 1) return 'Updated yesterday';
  return 'Updated $days days ago';
}