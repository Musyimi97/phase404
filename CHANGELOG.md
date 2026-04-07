# Changelog

All notable changes to PHASE 404 will be documented here.

## [1.0.0] - 2025

### Added
- TradingView Pine Script v5 indicator with full SMC visualization
  - BSL/SSL liquidity level detection and sweep markers
  - MSS (Market Structure Shift) detection and labeling
  - OTE Zone (Fib 61.8–78.6%) auto-drawn after MSS
  - Order Block detection (bullish and bearish)
  - Fair Value Gap detection (bullish and bearish)
  - Inversed Fair Value Gap detection
  - Breaker Block detection
  - London and NY Kill Zone session shading
  - Full confluence entry signals (LONG/SHORT labels)
  - 8 alert conditions
  - All components toggle-able from settings panel

- MT5 Expert Advisor (MQL5)
  - Full PHASE 404 trade logic automation
  - Dynamic lot sizing (risk % of balance)
  - Structure-based dynamic stop loss
  - Opposite liquidity level take profit
  - Partial close at TP1 (50% at 1.5R)
  - Break even automation
  - Optional trailing stop
  - Daily loss/profit limits
  - Max trades per day enforcement
  - Kill zone session filter
  - Live dashboard panel
  - Chart object drawing (liquidity, MSS, OTE zones)

- SMT Divergence Filter Module
  - Correlated pair divergence detection
  - Bullish and bearish SMT identification
  - Configurable divergence threshold
  - Chart markers for SMT signals
  - Alert and push notification support
  - Full reference guide for correlated pairs

- Backtest Configuration
  - Pre-tuned MT5 Strategy Tester .ini file
  - Multi-symbol test guide
  - Optimisation parameter ranges
  - Performance benchmark targets
  - Walk-forward testing methodology guide
