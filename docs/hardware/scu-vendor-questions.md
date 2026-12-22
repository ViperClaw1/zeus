# SCU EVMS Pro — OCPP integration questionnaire

To: Sicon Chat Union Electric Co., Ltd (SCU) — technical support / OCPP integration team
Stations: EVMS-320P, EVMS-360P, EVMS-400P, EVMS-480P (CSU III controller), 2 × CCS2 per station
Date: 2026-12-23

## Our setup

- Protocol: OCPP 1.6J (JSON over WebSocket). OCPP 2.0.1 is not planned for now.
- Central system: SteVe 3.15 (open source), behind a reverse proxy with a public TLS certificate (Let's Encrypt).
- Endpoint: `wss://<our-domain>/steve/websocket/CentralSystemService/<chargePointId>`, HTTP Basic Auth (Security Profile 1).
- Charging is started **only remotely**, from our mobile app: `RemoteStartTransaction` with a unique `idTag` per session (up to 20 characters). The customer pays per kWh from a prepaid wallet, so energy readings are used for billing.
- We use `Reset`, `UnlockConnector`, `TriggerMessage`, `RemoteStopTransaction`. No reservations, no smart charging, no firmware updates from our side.

Priority: **P0** — blocks commissioning or billing, needed first. **P1** — blocks a specific feature. **P2** — needed before the public launch.

Please answer each question by its number. Where a configuration key is involved, give its name, default value and allowed range.

## 1. Documents and access (P0)

1. Please send the **OCPP 1.6J integration guide** for the CSU III controller: supported messages and feature profiles (Core, Firmware Management, Local Auth List, Reservation, Smart Charging, Remote Trigger), and every vendor-specific `DataTransfer` message (`vendorId`, `messageId`, payload).
2. Please send the **full list of OCPP configuration keys** (standard and vendor-specific) with default values, as returned by `GetConfiguration`, and say which are read-only.
3. Which **firmware version** should we use for integration? Is there an OCPP conformance or certification report (for example, OCA) for it?
4. Please send the **complete error code list 600–971** (manual, Table 6-3) as a spreadsheet: code, description, category (stop reason / fault / warning / vehicle code), whether the connector goes to `Faulted`, whether charging stops, and the recommended action.
5. Can your engineer join a **remote integration session** to connect a test station to our server and run a test charge? Who changes the server URL on a station already installed in Almaty: your engineer remotely, or the site technician locally?

## 2. Connection and security (P0)

1. Where and how is the **central system URL** set: station screen menu, local web page, your diagnostic platform, or `ChangeConfiguration`? Can it be changed remotely? Is the `chargePointId` appended to the URL automatically? Is there a maximum URL length?
2. **`chargePointId`:** what is the default value (serial number?), can we change it, and which characters and length are allowed?
3. **TLS (`wss://`):** which TLS versions are supported? Is SNI sent? Does the station trust Let's Encrypt certificates (ISRG Root X1)? Can a custom root CA be installed? Does the station check the server hostname?
4. **Security Profile:** is Profile 1 (Basic Auth over TLS) supported? How is `AuthorizationKey` (password) set? Is Profile 2 supported?
5. **Your remote diagnostic platform:** can the station stay connected to it while it uses our central system? If not, how do you perform remote diagnostics and firmware updates for stations connected to a third-party central system?
6. **Connectivity:** LAN / 4G / Wi-Fi priority and automatic failover — how is it configured? Is a SIM card supplied, and how is the APN set? Which LTE bands does the 4G module support (Kazakhstan: Beeline, Kcell, Tele2/Altel)?
7. **Heartbeat:** does the station use the `interval` from the `BootNotification` response (we send 60 s)? Is `WebSocketPingInterval` supported, and what is the default?
8. **Reconnection:** after the connection drops, how soon and how often does the station retry? If the old socket is still half-open (typical on 4G), does it open a new connection, and does it handle the server closing the old one?
9. **After reconnecting**, does the station send `BootNotification` and a `StatusNotification` for every connector by itself? Which messages does it support in `TriggerMessage` (`StatusNotification`, `BootNotification`, `MeterValues`, `Heartbeat`)?
10. **Clock:** does the station sync time by NTP or take `currentTime` from `BootNotification` / `Heartbeat`? Are all OCPP timestamps sent in UTC with a `Z` suffix? Can the time zone be set (Almaty, UTC+5)?

## 3. Start of charging and authorization (P0)

1. **Remote start only:** how do we disable every local start method — password on the screen (default password `1`), IC / RFID cards, the station's own QR code, your mobile app, NAYAX reader, any free-charging or plug-and-charge mode — so that charging starts only after `RemoteStartTransaction` from our central system? If a local start still happens, which `idTag` does `StartTransaction` carry?
2. **Offline start:** what are the defaults of `LocalAuthorizeOffline`, `LocalPreAuthorize`, `AllowOfflineTxForUnknownId`, and the Local Authorization List? Can the station start charging while it has no connection to the central system? We need this disabled.
3. **`RemoteStartTransaction` with the connector `Available`** (cable not plugged in yet): is it accepted? How long does the station wait for the cable (`ConnectionTimeOut` default and range)? Is it accepted when the connector is `Preparing`?
4. How long does it take, typically and at most, from `RemoteStartTransaction` `Accepted` to `StartTransaction` on DC (cable check, insulation test, pre-charge)? Our start timeout is 60 s — is that enough?
5. **`AuthorizeRemoteTxRequests`:** does the station send `Authorize` for the `idTag` from `RemoteStartTransaction`? Can this be changed? What is the maximum `idTag` length?
6. **Charging mode after a remote start:** which mode does the station use ("auto to full", by SoC, by time)? Does the screen ask the driver for anything after a remote start? Can the driver stop the session on the screen, and which `StopTransaction.reason` is sent then?
7. **Price on the station screen:** does the station calculate and show its own cost or tariff at the end of a session? Can this be disabled, or can the price be set from the central system (`DataTransfer`)? Our price is set in our system, and the screen must not show a different amount.
8. **QR code on the station screen:** can its content be configured per connector, for example `https://<our-domain>/s/<stationId>?c=<connectorId>`? How (configuration key, `DataTransfer`, local settings)? Can it be hidden?

## 4. Energy metering (P0)

1. **MeterValues measurands:** which are supported and which are sent by default: `Energy.Active.Import.Register`, `Power.Active.Import`, `SoC`, `Current.Import`, `Voltage`, `Power.Offered`, `Temperature`? Is `MeterValuesSampledData` configurable?
2. **`MeterValueSampleInterval`:** is it supported, what is the default, and what is the minimum? We need 1–5 s during charging.
3. **Energy register:** is `Energy.Active.Import.Register` cumulative over the connector's lifetime or reset for each session? Unit (`Wh` or `kWh`) and decimals? Are `meterStart` / `meterStop` in `StartTransaction` / `StopTransaction` in Wh and taken from the same meter?
4. **SoC:** is it sent in `MeterValues` during DC charging from the first sample? What is sent when the vehicle does not report SoC?
5. **Context fields:** which `context`, `location` and `phase` values are used? Is power reported as a total per connector?
6. Is `StopTxnSampledData` supported, and does `StopTransaction` include `transactionData`?
7. **DC meter:** model, accuracy class, certification (MID or equivalent) and verification for commercial billing. Is the OCPP energy value read from this meter? Are signed meter values supported (error 949 mentions a metering signature)?

## 5. Stop of charging, offline operation and failures (P0)

1. **Loss of connection to the central system during charging** (error 737): does charging continue or stop? Is there a setting to stop energy delivery after N minutes without a connection, and what is the default? Our system cannot stop a station it cannot reach, so the station must do it.
2. **Offline queue:** while offline, does the station store `StartTransaction`, `StopTransaction` and `MeterValues`? Queue size? Are they sent after reconnecting in the original order with the original timestamps? Are `TransactionMessageAttempts` and `TransactionMessageRetryInterval` supported?
3. **`RemoteStopTransaction`:** how long until current stops and `StopTransaction` is sent? Which `reason` is used?
4. **Stops by the station itself** (SoC 100 %, code 668; vehicle request; fault): which `StopTransaction.reason` is sent? How do we receive the vendor stop code 600–699 over OCPP: `StatusNotification.vendorErrorCode`, `info`, `DataTransfer`, or only on the screen?
5. **Connector status sequence** in a normal session — please confirm or correct: `Available` → `Preparing` → `Charging` → (`SuspendedEV` / `SuspendedEVSE`) → `Finishing` → `Available`. When exactly is `SuspendedEV` sent — only when the vehicle has finished, or also during a temporary pause? Does the connector stay `Finishing` until the cable is unplugged?
6. **Power loss or reboot during a transaction:** after boot, does the station send `StopTransaction` for the interrupted transaction (`PowerLoss` / `Reboot`) with the final meter value, or does it report the connector `Available` without `StopTransaction`?
7. **Emergency stop (EPO) during charging:** which `StopTransaction.reason`, `errorCode` and `vendorErrorCode` are sent? How does the connector return to `Available` after EPO is reset?

## 6. Status and error reporting (P0)

1. **`StatusNotification`:** in which format is `vendorErrorCode` sent (for example `"612"`, `"0x264"`, `"E612"`)? Is the `info` field used? Is a status sent for `connectorId 0` (the whole station)?
2. Are warnings (errors that do not stop the connector) sent with an unchanged status, or not sent at all? When several errors are active, which one is reported?

## 7. Remote commands (P1)

1. **`Reset` Soft and Hard:** what does each do on this station? If a transaction is active, does the station stop it and send `StopTransaction` (`SoftReset` / `HardReset`) before rebooting? How long until it reconnects?
2. **`UnlockConnector`** on a DC CCS2 connector: is it supported? What happens during an active transaction (is it stopped first)? Which responses can it return?

## 8. Station information (P2)

1. **`BootNotification`:** exact values of `chargePointVendor`, `chargePointModel`, `chargePointSerialNumber`, `firmwareVersion`, `meterSerialNumber` for each model (320P / 360P / 400P / 480P). Are guns A / B always `connectorId` 1 / 2?
2. **Firmware releases:** how can we learn the latest firmware version for a model (release notes, mailing list, portal)? Who installs updates on stations connected to our central system?
3. **Power per connector:** with dynamic power sharing, can one gun deliver the full station power when the other is idle (for example, up to 320 kW on EVMS-320P), or is each gun limited (160 kW)?
