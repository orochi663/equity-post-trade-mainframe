# Retail Equity — Post‑Trade (Mainframe-Style) Demo

This project simulates a **mainframe‑style** retail equity post‑trade flow in COBOL. 
It keeps the logic familiar to middle/back office teams and adds three *widely used* analytics pieces:
- **Tick/Quote Bar‑Building** (OHLCV, VWAP)
- **Windowed Statistics** (rolling mean/std over bars)
- **Quantiles/Percentiles** (P50/P95/P99) for slippage

> Note: Comments emphasize business intent and batch behavior. There are **no references** to acceleration hardware.
> The same flow can be modernized later to a streaming job (e.g., Flink) for a CPU‑only or CPU+accelerator comparison.

## Data Flow

```
TRADES.DAT ──► VALIDATE-TRADES ──► VALIDATED.DAT
                            │
                            ├─► SORT-VALIDATED (acct,symbol,date) ──► SORTED-VALID.DAT
                            └─► SORT-TRADES-MINUTE (symbol,date,minute) ──► TRADES-BY-MINUTE.DAT

QUOTES.DAT ──► BUILD-BARS (symbol,date,minute → OHLCV,VWAP) ──► BARS.DAT
BARS.DAT   ──► WINDOW-STATS (rolling 5-min mean/std) ──► WINDOW-STATS.DAT

TRADES-BY-MINUTE.DAT + BARS.DAT ──► COMPUTE-SLIPPAGE ──► SLIPPAGE.DAT
SLIPPAGE.DAT ──► QUANTILES (per account,symbol,date) ──► QUANTILES.DAT

SORTED-VALID.DAT ──► NET-AGGREGATE ──► NET-OUT.DAT ──► CLEARING ──► OBLIGATIONS.DAT ──► POST-GL ──► GL-POST.DAT
```

## Programs
- `VALIDATE-TRADES.CBL` — sanity checks + normalization (maps trade date/time, price, gross).
- `SORT-VALIDATED.CBL` — groups by (account,symbol,trade-date) for netting scans.
- `SORT-TRADES-MINUTE.CBL` — sorts trades by (symbol,date,minute) for joining with bars.
- `NET-AGGREGATE.CBL` — per (account,symbol,date) buy/sell netting with fees/taxes/clearing.
- `CLEARING.CBL` — deliver/receive obligations and cash directions.
- `POST-GL.CBL` — double-entry postings for net security and expenses.
- `BUILD-BARS.CBL` — per‑symbol per‑minute OHLCV + VWAP from quotes.
- `WINDOW-STATS.CBL` — rolling 5‑minute mean/std of close price per symbol.
- `COMPUTE-SLIPPAGE.CBL` — merge‑join trades to bars (by symbol/date/minute) and compute slippage in bps.
- `QUANTILES.CBL` — P50/P95/P99 per (account,symbol,date) using a fixed‑bin histogram estimator.
- `MAIN-POST-TRADE.CBL` — orchestrates the full batch.

## Copybooks (record layouts)
- `TRADE.CPY`, `VALIDATED-TRADE.CPY`, `NET-KEY.CPY`, `NET-RECORD.CPY`, `CLEARING-OBL.CPY`, `GL-ENTRY.CPY`
- `QUOTE.CPY`, `BAR.CPY`, `SLIPPAGE.CPY`, `QUANTILE.CPY`

## Notes
- Sorting stages use COBOL `SORT` with input/output procedures to keep the code portable.
- Windowed stats use a small ring buffer (5 bars) per symbol in a single pass (assumes bars are grouped by symbol).
- Quantiles use a 201-bin histogram on slippage in **basis points** within [-1000, +1000] bps; adjust bounds as needed.
