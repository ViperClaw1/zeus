/// What the client limits a session by (`StartSessionRequest.limit`).
enum LimitUnit { money, energy }

/// Lowest limits the API accepts (openapi `StartSessionRequest.limit`).
const minAmount = 10000; // tiyn, 100 ₸
const minEnergyWh = 1000; // 1 kWh

/// A limit: `value` is tiyn for `LimitUnit.money`, Wh for
/// `LimitUnit.energy`.
typedef ChargeLimit = ({LimitUnit unit, int value});

/// Why «Начать зарядку» is blocked before any request.
enum LimitError { tooSmall, lowBalance, overBalance }

/// Hold the backend takes for the limit: the sum itself, or kWh × tariff
/// rounded up to a tiyn (charging-session.md, Н6).
int holdFor(ChargeLimit l, int pricePerKwh) =>
    l.unit == LimitUnit.money ? l.value : (l.value * pricePerKwh + 999) ~/ 1000;

/// Wh a sum buys at the tariff, rounded down: the «≈ N кВт·ч» hint.
int whFor(int tiyn, int pricePerKwh) =>
    pricePerKwh <= 0 ? 0 : tiyn * 1000 ~/ pricePerKwh;

/// Balance < 100 ₸ blocks any start (402 on the server); a hold above the
/// balance would be refused too. Unknown [balance] — the server decides.
LimitError? limitError(ChargeLimit l, int pricePerKwh, int? balance) {
  if (balance != null && balance < minAmount) return LimitError.lowBalance;
  final min = l.unit == LimitUnit.money ? minAmount : minEnergyWh;
  if (l.value < min) return LimitError.tooSmall;
  if (balance != null && holdFor(l, pricePerKwh) > balance) {
    return LimitError.overBalance;
  }
  return null;
}
