String _two(int v) => v.toString().padLeft(2, '0');

String formatTime(DateTime d) => "${_two(d.hour)}:${_two(d.minute)}";

String formatDateTime(DateTime d) =>
    '${_two(d.day)}/${_two(d.year)} ${formatTime(d)}';

String formatPath(List<String> path) => path.join(' -> ');
