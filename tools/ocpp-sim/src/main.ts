import { parseArgs } from 'node:util';
import { VirtualStation } from './station.ts';

const HELP = `Virtual OCPP 1.6J charge point.

  node src/main.ts --url ws://localhost:8180/steve/websocket/CentralSystemService --id SIM-1

  --url             CSMS base URL; the station id is appended as the last path segment
  --id              chargePointId (default SIM-1)
  --password        Basic Auth password (Security Profile 1)
  --connectors      number of connectors (default 2)
  --power           kW per connector (default 160)
  --meter-interval  MeterValues period, s (default 10)
  --drop-after      once a transaction runs, drop the network after N s ...
  --drop-for        ... for M s (default 30), then reconnect and flush the queue
  --quiet           do not print OCPP frames

Remote commands (RemoteStart/Stop, Reset, UnlockConnector, TriggerMessage) are answered
as a real station would. Ctrl+C to stop.
`;

const { values: a } = parseArgs({
  options: {
    url: { type: 'string' },
    id: { type: 'string', default: 'SIM-1' },
    password: { type: 'string' },
    connectors: { type: 'string', default: '2' },
    power: { type: 'string', default: '160' },
    'meter-interval': { type: 'string', default: '10' },
    'drop-after': { type: 'string' },
    'drop-for': { type: 'string', default: '30' },
    quiet: { type: 'boolean', default: false },
    help: { type: 'boolean', default: false },
  },
});

if (a.help || !a.url) {
  process.stdout.write(HELP);
  process.exit(a.help ? 0 : 1);
}

const log = (line: string) => process.stdout.write(`${new Date().toISOString().slice(11, 23)} ${line}\n`);
const station = new VirtualStation({
  url: `${a.url.replace(/\/$/, '')}/${encodeURIComponent(a.id)}`,
  connectors: Number(a.connectors),
  powerKw: Number(a.power),
  meterIntervalSec: Number(a['meter-interval']),
  log: (line) => (a.quiet && /^[←→]/.test(line) ? undefined : log(line)),
  ...(a.password ? { password: a.password } : {}),
});

await station.boot();
log(`station ${a.id} online`);

if (a['drop-after']) {
  const dropAfter = Number(a['drop-after']);
  const watch = setInterval(() => {
    if (!station.activeTransactions.length) return;
    clearInterval(watch);
    setTimeout(() => void station.dropFor(Number(a['drop-for'])), dropAfter * 1000);
  }, 500);
}

process.on('SIGINT', () => {
  station.shutdown();
  process.exit(0);
});
