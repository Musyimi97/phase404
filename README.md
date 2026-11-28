<div align="center">

# PHASE 404 — Smart Money Trading System

**A complete, open-source Smart Money Concepts (SMC) trading toolkit**  
TradingView Indicator + MT5 Expert Advisor + Backtesting Config

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Pine Script v5](https://img.shields.io/badge/Pine%20Script-v5-brightgreen)](indicator/)
[![MQL5](https://img.shields.io/badge/MQL5-MT5-blue)](ea/)
[![Stars](https://img.shields.io/github/stars/Musyimi97/phase404?style=social)](https://github.com/Musyimi97/phase404/stargazers)
[![Forks](https://img.shields.io/github/forks/Musyimi97/phase404?style=social)](https://github.com/Musyimi97/phase404/network/members)

> Built on the PHASE 404 strategy by [@PHASE4o4](https://instagram.com/PHASE4o4) — Wyckoff AMD, Liquidity, MSS, OTE, and Smart Money Divergence, coded into a fully mechanical system.

---

**⭐ If this helped you, please star the repo — it helps other traders find it for free.**

</div>

---

## 📑 Table of Contents

- [What Is This?](#what-is-this)
- [Strategy Architecture](#strategy-architecture)
- [TradingView Indicator](#tradingview-indicator)
- [MT5 Expert Advisor (EA)](#mt5-expert-advisor-ea)
- [SMT Divergence Filter](#smt-divergence-filter)
- [Backtesting](#backtesting)
- [Installation](#installation)
- [Settings Reference](#settings-reference)
- [FAQ](#faq)
- [Contributing](#contributing)
- [License](#license)

---

## What Is This?

PHASE 404 is a **fully mechanical Smart Money Concepts trading system** that automates the core logic taught in the PHASE 404 strategy guide. It removes discretion from the process and enforces rule-based execution.

The system consists of three components:

| Component | File | Platform | Purpose |
|---|---|---|---|
| Indicator | `PHASE404_Indicator.pine` | TradingView | Visualise all SMC concepts on chart |
| Expert Advisor | `PHASE404_EA.mq5` | MT5 | Auto-execute trades based on rules |
| SMT Filter | `PHASE404_SMT_Filter.mq5` | MT5 | Filter signals using correlated pair divergence |
| Backtest Config | `PHASE404_Backtest.ini` | MT5 Strategy Tester | Pre-configured backtesting setup |

**This is NOT a get-rich-quick signal bot.** It is a structured framework that automates a skill-based methodology. You still need to understand the strategy to trade it effectively.

---

## Strategy Architecture

The system follows a strict sequential logic. Every component must align before a trade fires.

```
┌─────────────────────────────────────────────────────────────────┐
│                    PHASE 404 TRADE LOGIC FLOW                   │
└─────────────────────────────────────────────────────────────────┘

  STEP 1: MARK LIQUIDITY
  ┌──────────────────────────────────────┐
  │  Scan 15m chart for swing highs/lows │
  │  BSL = Buy Side Liquidity (highs)    │
  │  SSL = Sell Side Liquidity (lows)    │
  └──────────────┬───────────────────────┘
                 │
                 ▼
  STEP 2: WAIT FOR SWEEP (Manipulation Phase)
  ┌──────────────────────────────────────┐
  │  Price wicks THROUGH a BSL or SSL    │
  │  Candle closes BACK inside range     │
  │  = Stop hunt confirmed               │
  └──────────────┬───────────────────────┘
                 │
                 ▼
  STEP 3: CONFIRM MSS (Market Structure Shift)
  ┌──────────────────────────────────────┐
  │  After SSL swept → price breaks      │
  │  above recent swing high = Bull MSS  │
  │  After BSL swept → price breaks      │
  │  below recent swing low = Bear MSS   │
  └──────────────┬───────────────────────┘
                 │
                 ▼
  STEP 4: DETECT OTE ZONE
  ┌──────────────────────────────────────┐
  │  Fib drawn: manipulation extreme     │
  │  to MSS break point                  │
  │  OTE Zone = 61.8% to 78.6%          │
  │  EQ level = 50%                      │
  └──────────────┬───────────────────────┘
                 │
                 ▼
  STEP 5: SMT DIVERGENCE CHECK
  ┌──────────────────────────────────────┐
  │  Compare primary pair vs correlated  │
  │  BULLISH SMT: Primary LL, Corr fails │
  │  BEARISH SMT: Primary HH, Corr fails │
  │  → Confirms Smart Money intent       │
  └──────────────┬───────────────────────┘
                 │
                 ▼
  STEP 6: ENTRY TRIGGER
  ┌──────────────────────────────────────┐
  │  Price retraces INTO OTE zone        │
  │  Candle closes bullish (long) or     │
  │  bearish (short) inside OTE          │
  │  Must be in KILL ZONE                │
  │  (London 02-05 / NY 07-10 NY time)   │
  └──────────────┬───────────────────────┘
                 │
                 ▼
  STEP 7: TRADE MANAGEMENT
  ┌──────────────────────────────────────┐
  │  SL: Below OTE 78.6% + buffer        │
  │      OR below swept liquidity level  │
  │  TP1: 50% closed at 1.5R            │
  │  TP2: Remaining at opposite BSL/SSL  │
  │  BE: SL moved to entry at 1.5R      │
  └──────────────────────────────────────┘
```

### Key Concepts Defined

| Term | Definition |
|---|---|
| **BSL** | Buy Side Liquidity — swing highs where short sellers place stops |
| **SSL** | Sell Side Liquidity — swing lows where long traders place stops |
| **Sweep** | Price wicks through a liquidity level then closes back — stop hunt complete |
| **MSS** | Market Structure Shift — break of structure confirming directional change |
| **OTE** | Optimal Trade Entry — Fib 61.8–78.6% retracement zone for high-probability entry |
| **OB** | Order Block — last opposing candle before a strong impulse move |
| **FVG** | Fair Value Gap — 3-candle imbalance; price tends to fill these |
| **IFVG** | Inversed FVG — partially filled FVG that flips to support/resistance |
| **Breaker** | Invalidated order block that flips role (support becomes resistance, and vice versa) |
| **SMT** | Smart Money Technique Divergence — two correlated pairs diverge at key levels |
| **Kill Zone** | High-liquidity session windows: London Open & NY Open |
| **AMD** | Accumulation → Manipulation → Distribution (Wyckoff phases) |

---

## TradingView Indicator

### What It Shows

The indicator plots all SMC concepts directly on your TradingView chart:

```
Visual Element        Color Default    Meaning
─────────────────────────────────────────────────────────────
BSL Line (dashed)     Gold             Buy side liquidity level
SSL Line (dashed)     Gold             Sell side liquidity level
Sweep Marker (X)      Green/Red        Liquidity sweep confirmed
MSS Line + Label      Cyan/Orange      Structure shift confirmed
OTE Box               Blue (semi)      Fib 61.8–78.6% entry zone
EQ Line (dotted)      Yellow           50% equilibrium
Order Block (box)     Green/Red        Institutional order zone
FVG (box)             Teal/Orange      Fair value gap imbalance
IFVG (box)            Lime/Pink        Inversed fair value gap
Breaker (box)         Aqua/Coral       Flipped order block
London KZ (bg)        Dark Blue        London kill zone hours
NY KZ (bg)            Dark Purple      NY open kill zone hours
LONG Signal ▲         Bright Green     Full confluence long signal
SHORT Signal ▼        Bright Red       Full confluence short signal
```

### Installation (TradingView)

1. Open [TradingView](https://tradingview.com) and open any chart
2. Click **Pine Script Editor** at the bottom of the screen
3. Delete **all** existing code in the editor, including the `//@version=6` line — the editor must be empty
4. Open the [raw indicator source](https://raw.githubusercontent.com/Musyimi97/phase404/main/indicator/PHASE404_Indicator.pine) and copy the entire page (the code itself, not the filename)
5. Paste into the editor — line 1 should read `//@version=5`
6. Click **Save**, then **Add to chart**
7. Configure settings via the indicator's settings panel (⚙️ icon)

> **`"pine" is not a valid statement` (CE10197)?** The filename `PHASE404_Indicator.pine` was typed into the editor instead of the file's contents. Clear the editor and paste the code from the raw link above.

### Recommended Chart Setup

```
Primary chart:   15-minute (mark BSL/SSL, bias)
Execution chart: 1-minute or 5-minute (confirmation + entry)
```

Enable/disable each component from the settings panel:

- `💧 Liquidity Levels` — toggle BSL/SSL per timeframe
- `🔄 MSS` — market structure shift detection
- `🎯 OTE Zone` — Fibonacci OTE box
- `📦 Order Blocks` — OB detection
- `⚡ FVGs` — fair value gaps
- `🔁 IFVGs` — inversed FVGs
- `💥 Breaker Blocks` — breaker detection
- `⏰ Kill Zones` — session time shading
- `🚦 Entry Signals` — combined confluence alerts

### Setting Alerts

1. Right-click the indicator on chart → **Add Alert**
2. Available alert conditions:
   - `P404: BSL Swept` — buy side liquidity swept
   - `P404: SSL Swept` — sell side liquidity swept
   - `P404: Bullish MSS` — structure shift confirmed bullish
   - `P404: Bearish MSS` — structure shift confirmed bearish
   - `P404: LONG Signal 🟢` — full confluence long setup
   - `P404: SHORT Signal 🔴` — full confluence short setup
   - `P404: Bullish FVG` — bullish imbalance formed
   - `P404: Bearish FVG` — bearish imbalance formed

### Notifications (v2)

`PHASE404_Indicator_v2.pine` sends rich notifications through a single alert:

1. Add the indicator, then click **Create Alert** (⏰) on the chart
2. **Condition:** `P404` → **Any alert() function call**
3. **Notifications** tab: tick *Notify in app* (push to the TradingView phone app), *Send email*, or *Webhook URL* (paid plans; use it to forward to Telegram/Discord)
4. Choose which events notify in the indicator's `🔔 Notifications` settings: LONG/SHORT entries and valid MSS are on by default; liquidity sweeps, new FVGs and POC/VAH/VAL touches are opt-in

Messages fire once per closed bar and include symbol, timeframe, price, the OTE band and volume profile levels, e.g.
`🟢 P404 LONG — XAUUSD 15 @ 3652.32 | OTE 3648.10–3650.45 | POC 3655.00 VAH 3661.20 VAL 3644.80`

### Fixed Range Volume Profile (v2)

When you add the indicator, TradingView asks you to click the **start** and **end** of the range on the chart (drag the markers later to move it). The `📊 Volume Profile` group draws the up/down volume histogram, **POC** (busiest price), and **VAH/VAL** (value area, 70% by default).

- Turn on `🚦 Entry Signal → Require volume profile confluence` to only take OTE entries whose bar touches POC, VAH or VAL. Levels lock in once the range has ended.
- On XAU and FX, most feeds report tick volume, so the profile shape is reliable but the volume numbers are not exchange volume.

---

## MT5 Expert Advisor (EA)

### What It Does

The EA automates the full PHASE 404 trade logic on MetaTrader 5:

- Scans for BSL/SSL on every new bar close
- Detects liquidity sweeps with configurable pip buffer
- Confirms MSS before arming the OTE zone
- Waits for price to retrace into the 61.8–78.6% OTE
- Filters trades using SMT divergence (optional)
- Only enters during London or NY Kill Zones
- Calculates lot size dynamically based on risk % of balance
- Places SL below/above structure (OTE bot + buffer, or swept level)
- Sets TP at the opposite liquidity level (BSL for longs, SSL for shorts)
- Manages trades: break even, partial close, optional trailing stop
- Enforces daily loss/profit limits and max trades per day

### Installation (MT5)

1. Open MetaTrader 5
2. Click **File → Open Data Folder**
3. Navigate to `MQL5 → Experts`
4. Copy `PHASE404_EA.mq5` and `PHASE404_SMT_Filter.mq5` into this folder
5. Back in MT5, open **MetaEditor** (`F4`)
6. In the Navigator, find `Experts → PHASE404_EA`
7. Right-click → **Compile** (or press `F7`)
8. Confirm 0 errors in the output tab
9. Back in MT5, open a chart for your instrument
10. In the Navigator panel, drag `PHASE404_EA` onto the chart
11. Configure inputs in the dialog that appears
12. Ensure **AutoTrading** is enabled (green button in toolbar)

### EA Input Parameters

#### 💰 Risk Management

| Parameter | Default | Description |
|---|---|---|
| `RiskPercent` | 1.0 | % of account balance risked per trade |
| `MaxDailyLossPct` | 3.0 | EA stops trading if daily loss hits this % |
| `MaxDailyProfitPct` | 6.0 | EA stops trading after hitting daily profit target |
| `MaxTradesPerDay` | 3 | Maximum trades allowed per session day |
| `MinLotSize` | 0.01 | Minimum lot size floor |
| `MaxLotSize` | 10.0 | Maximum lot size ceiling |

#### 📊 Market Structure

| Parameter | Default | Description |
|---|---|---|
| `SwingLookback` | 10 | Bars used to identify swing highs/lows |
| `LiqLookback` | 50 | How many bars back to scan for BSL/SSL |
| `SweepBuffer` | 5.0 | Pip buffer confirming a valid sweep |
| `MSSLookback` | 5 | Sensitivity of MSS detection |

#### 🎯 OTE Zone

| Parameter | Default | Description |
|---|---|---|
| `OTE_High` | 0.618 | Upper Fib level for OTE zone |
| `OTE_Low` | 0.786 | Lower Fib level for OTE zone |
| `EQ_Level` | 0.500 | Equilibrium reference level |

#### ⚙️ Trade Execution

| Parameter | Default | Description |
|---|---|---|
| `UseKillZones` | true | Restrict entries to kill zone hours |
| `UseLondonKZ` | true | Trade London Open (02:00–05:00 NY) |
| `UseNYKZ` | true | Trade NY Open (07:00–10:00 NY) |
| `MagicNumber` | 404 | Unique ID for this EA's trades |

#### 🛡️ Stop Loss

| Parameter | Default | Description |
|---|---|---|
| `SL_BufferPips` | 3.0 | Extra pips added beyond structure SL |
| `UseBreakEven` | true | Auto-move SL to entry after trigger |
| `BreakEvenTrigger` | 1.5 | RR ratio that activates break even |
| `UseTrailStop` | false | Optional trailing stop |

#### 🎯 Take Profit

| Parameter | Default | Description |
|---|---|---|
| `UsePartialClose` | true | Close 50% of position at TP1 |
| `TP1_RR` | 1.5 | RR ratio to trigger partial close |
| `TP2_Liquidity` | true | Remaining position targets opposite BSL/SSL |

#### 📡 SMT Divergence

| Parameter | Default | Description |
|---|---|---|
| `UseSMTFilter` | true | Require SMT divergence for entry |
| `SMTCorrelatedPair` | GBPUSD | Pair to compare against primary |
| `SMTLookback` | 10 | Bars back to identify SMT swings |
| `SMTDivThreshold` | 0.0003 | Minimum divergence to qualify as SMT |

### Dashboard

The EA displays a live dashboard via chart comment:

```
╔══════════════════════════════╗
║     PHASE 404 SMART MONEY    ║
╠══════════════════════════════╣
║ Symbol  : EURUSD             ║
║ Bias    : BULLISH            ║
║ KZ      : ✅ NY Open KZ     ║
╠══════════════════════════════╣
║ BSL     : 1.09234 ✔ SWEPT   ║
║ SSL     : 1.08812            ║
║ MSS     : ▲ BULL             ║
║ OTE     : 🎯 ACTIVE          ║
╠══════════════════════════════╣
║ Trades  : 1/3                ║
║ Open    : 1                  ║
║ Balance : 10000.00           ║
║ Equity  : 10123.50           ║
║ Day PnL : +1.24%             ║
╠══════════════════════════════╣
║ Risk    : 1.0% | DD: 3.0%   ║
║ Status  : 🟢 ACTIVE          ║
╚══════════════════════════════╝
```

---

## SMT Divergence Filter

SMT (Smart Money Technique) Divergence is an advanced confluence filter that compares two correlated instruments. When they diverge at key levels, it confirms institutional manipulation.

### How It Works

```
BEARISH SMT (Short Signal):
  EURUSD makes a NEW HIGHER HIGH  →  ✅
  GBPUSD FAILS to make new high   →  ✅ Divergence confirmed
  = Smart Money not supporting the move → SELL signal

BULLISH SMT (Long Signal):
  EURUSD makes a NEW LOWER LOW    →  ✅
  GBPUSD FAILS to make new low    →  ✅ Divergence confirmed
  = Smart Money not supporting the drop → BUY signal
```

### Recommended Correlated Pairs

| Primary | Correlated | Correlation | Notes |
|---|---|---|---|
| EURUSD | GBPUSD | ~+0.85 | Most reliable SMT pair |
| GBPUSD | EURUSD | ~+0.85 | Reverse of above |
| USDJPY | USDCHF | ~+0.80 | USD strength pairs |
| XAUUSD | XAGUSD | ~+0.88 | Gold vs Silver |
| NAS100 | US500 | ~+0.95 | Index divergence |
| BTCUSD | ETHUSD | ~+0.80 | Crypto pairs |

---

## Backtesting

### Quick Start

1. Open MT5 → Press `Ctrl+R` (Strategy Tester)
2. Click the **Settings gear icon** → **Load**
3. Select `backtest/PHASE404_Backtest.ini`
4. Click **Start**

### Recommended Test Parameters

```
Symbol:     EURUSD
Timeframe:  M15
Model:      Every tick (real)
Deposit:    $10,000
Dates:      Jan 2023 – Dec 2024 (minimum)
```

### Performance Benchmarks

| Metric | Minimum | Target | Excellent |
|---|---|---|---|
| Net Profit | > 0% | > 20%/yr | > 40%/yr |
| Profit Factor | > 1.2 | > 1.5 | > 2.0 |
| Max Drawdown | < 20% | < 12% | < 8% |
| Win Rate | > 35% | > 45% | > 55% |
| Sharpe Ratio | > 0.5 | > 1.0 | > 1.5 |
| Total Trades | > 50 | > 100 | > 200 |

> **Note:** SMC strategies typically produce 40–50% win rates with high RR ratios (1:2 to 1:5). Do not optimise for win rate alone — focus on profit factor and drawdown.

### Walk-Forward Testing (Avoid Curve-Fitting)

```
In-sample  (optimise): Jan 2022 — Dec 2023
Out-of-sample (verify): Jan 2024 — Dec 2024

Rule: If OOS performance is within 70% of IS results → strategy is robust
      If OOS drops more than 30% → likely over-fitted, re-evaluate
```

### Optimisation Parameter Ranges

| Parameter | Start | Step | Stop |
|---|---|---|---|
| RiskPercent | 0.5 | 0.5 | 2.0 |
| SwingLookback | 5 | 5 | 20 |
| SweepBuffer | 2.0 | 1.0 | 8.0 |
| OTE_High | 0.500 | 0.059 | 0.618 |
| OTE_Low | 0.618 | 0.059 | 0.786 |
| BreakEvenTrigger | 1.0 | 0.5 | 2.5 |

---

## Repository Structure

```
phase404/
│
├── indicator/
│   └── PHASE404_Indicator.pine      # TradingView Pine Script v5 indicator
│
├── ea/
│   ├── PHASE404_EA.mq5              # MT5 Expert Advisor (main)
│   └── PHASE404_SMT_Filter.mq5     # SMT Divergence filter module
│
├── backtest/
│   └── PHASE404_Backtest.ini        # MT5 Strategy Tester config
│
├── docs/
│   └── images/                      # Screenshots and diagrams
│
├── .github/
│   └── ISSUE_TEMPLATE/              # Bug report & feature request templates
│
├── README.md                        # This file
├── CONTRIBUTING.md                  # How to contribute
├── CHANGELOG.md                     # Version history
└── LICENSE                          # MIT License
```

---

## FAQ

**Q: What markets does this work on?**  
A: The strategy is designed for Forex majors, Gold (XAUUSD), and indices (NAS100, US500). It can be applied to any liquid market with clear institutional order flow.

**Q: What timeframe should I trade?**  
A: Mark liquidity and bias on the 15-minute chart. Execute trades on the 1-minute or 5-minute chart as per the PHASE 404 methodology.

**Q: The EA isn't placing trades — why?**  
A: Check these in order: (1) AutoTrading is enabled in MT5, (2) you are in a Kill Zone session, (3) a liquidity sweep has occurred, (4) MSS has been confirmed, (5) price is in the OTE zone, (6) check the EA logs in the Experts tab.

**Q: Can I use this on a prop firm account?**  
A: Yes, but configure the daily loss limit (`MaxDailyLossPct`) to match your firm's drawdown rules. Set `MaxTradesPerDay` conservatively. Always paper trade first.

**Q: The SMT filter keeps blocking my trades.**  
A: Either the correlated pair isn't diverging, or your `SMTDivThreshold` is too tight. Try increasing it slightly, or temporarily set `UseSMTFilter=false` to see if trades fire without it.

**Q: Do I need to run the indicator AND the EA?**  
A: No. The indicator is for manual traders who want visual signals. The EA is for automated execution. You can use either independently, or both together for visual confirmation.

**Q: Is this a holy grail?**  
A: No. No system is. This is a structured, repeatable framework based on proven SMC principles. Losses will occur. Stick to proper risk management and treat it as a probability game.

---

## Contributing

Contributions are welcome and encouraged. This is a community project.

**How to contribute:**

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Make your changes and test thoroughly
4. Commit: `git commit -m "Add: your feature description"`
5. Push: `git push origin feature/your-feature`
6. Open a Pull Request with a clear description

**Ideas for contributions:**
- Additional POI types (e.g. Premium/Discount arrays)
- Higher timeframe bias filter (HTF + LTF alignment)
- Session-based liquidity mapping
- Telegram/Discord bot integration for alerts
- Backtest result analysis scripts (Python/R)
- Additional correlated pair mappings for SMT
- Multi-timeframe dashboard panel
- Paper trading mode toggle

See [CONTRIBUTING.md](CONTRIBUTING.md) for full guidelines.

---

## Disclaimer

> This software is provided for **educational purposes only**. Trading financial markets carries significant risk of loss. Past performance is not indicative of future results. The authors of this project are not financial advisors. Always backtest thoroughly before using on a live account. Never risk money you cannot afford to lose.

---

## License

MIT License — free to use, modify, and distribute with attribution.  
See [LICENSE](LICENSE) for full terms.

---

<div align="center">

**Built with ❤️ for the trading community**

Based on the PHASE 404 strategy by [@PHASE4o4](https://instagram.com/PHASE4o4)

⭐ **Star this repo if it helped you — it costs nothing and helps other traders find it.**

</div>
