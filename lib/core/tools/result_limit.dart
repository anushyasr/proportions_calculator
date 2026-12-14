/// The largest result a tool shows.
const double maxResult = 1e15;

/// True when [value] is not finite or too large to show.
bool isTooLarge(double value) => !value.isFinite || value.abs() > maxResult;
