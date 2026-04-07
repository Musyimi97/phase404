//+------------------------------------------------------------------+
//|              PHASE 404 — SMT Divergence Filter Module            |
//|   Smart Money Technique (SMT) Divergence between correlated      |
//|   pairs (e.g. EURUSD & GBPUSD, XAUUSD & DXY, NAS100 & SPX500)  |
//|                                                                  |
//|   HOW IT WORKS:                                                  |
//|   When two correlated instruments move together, but one makes   |
//|   a new high/low while the other FAILS to — that divergence      |
//|   signals Smart Money manipulation and a likely reversal.        |
//|                                                                  |
//|   BULLISH SMT: Primary makes LOWER LOW, Correlated FAILS to     |
//|                → Bullish reversal signal                         |
//|   BEARISH SMT: Primary makes HIGHER HIGH, Correlated FAILS to   |
//|                → Bearish reversal signal                         |
//+------------------------------------------------------------------+

#property copyright "PHASE 404"
#property version   "1.00"

//+------------------------------------------------------------------+
//| SMT DIVERGENCE INPUTS (add to main EA inputs section)            |
//+------------------------------------------------------------------+
input group "📡 SMT Divergence Filter"
input bool   UseSMTFilter       = true;          // Enable SMT Divergence filter
input string SMTCorrelatedPair  = "GBPUSD";      // Correlated pair to compare
// Common pairs:
//   EURUSD  ↔  GBPUSD   (both USD pairs, highly correlated)
//   XAUUSD  ↔  XAGUSD   (Gold vs Silver)
//   NAS100  ↔  US500    (Nasdaq vs S&P)
//   BTCUSD  ↔  ETHUSD   (Crypto correlation)
input int    SMTLookback        = 10;            // Bars to look back for SMT pivot
input double SMTDivThreshold    = 0.0003;        // Min divergence threshold (price diff)
input bool   SMTRequireKillZone = true;          // SMT only valid in kill zone

//+------------------------------------------------------------------+
//| SMT DIVERGENCE DETECTION STRUCTURE                               |
//+------------------------------------------------------------------+
struct SMTResult
{
    bool   bullish;       // Bullish SMT divergence found
    bool   bearish;       // Bearish SMT divergence found
    double primaryHigh;   // Primary pair swing high
    double primaryLow;    // Primary pair swing low
    double corrHigh;      // Correlated pair swing high
    double corrLow;       // Correlated pair swing low
    string description;   // Human readable description
};

//+------------------------------------------------------------------+
//| MAIN SMT DETECTION FUNCTION                                       |
//| Call this from your CheckEntrySignal() before placing trades     |
//+------------------------------------------------------------------+
SMTResult DetectSMTDivergence(string primarySymbol, string corrSymbol, int lookback)
{
    SMTResult result;
    result.bullish     = false;
    result.bearish     = false;
    result.description = "No SMT";

    // ── Validate correlated symbol ────────────────────────────────
    if(!SymbolSelect(corrSymbol, true))
    {
        Print("PHASE 404 SMT: Correlated symbol '", corrSymbol, "' not found in Market Watch.");
        return result;
    }

    // ── Get recent bars for both instruments ──────────────────────
    int bars = MathMin(lookback, Bars(primarySymbol, PERIOD_CURRENT) - 1);
    if(bars < 3) return result;

    // ── Find swing high & low on PRIMARY symbol ───────────────────
    double primarySwingHigh = 0;
    double primarySwingLow  = DBL_MAX;
    int    primaryHighBar   = 0;
    int    primaryLowBar    = 0;

    for(int i = 1; i < bars; i++)
    {
        double h = iHigh(primarySymbol, PERIOD_CURRENT, i);
        double l = iLow(primarySymbol,  PERIOD_CURRENT, i);

        if(h > primarySwingHigh) { primarySwingHigh = h; primaryHighBar = i; }
        if(l < primarySwingLow)  { primarySwingLow  = l; primaryLowBar  = i; }
    }

    // ── Get the timestamp of those swings ────────────────────────
    datetime highTime = iTime(primarySymbol, PERIOD_CURRENT, primaryHighBar);
    datetime lowTime  = iTime(primarySymbol, PERIOD_CURRENT, primaryLowBar);

    // ── Find corresponding bars on CORRELATED symbol ──────────────
    int corrHighBar = iBarShift(corrSymbol, PERIOD_CURRENT, highTime, false);
    int corrLowBar  = iBarShift(corrSymbol, PERIOD_CURRENT, lowTime,  false);

    if(corrHighBar < 0 || corrLowBar < 0) return result;

    double corrHigh = iHigh(corrSymbol, PERIOD_CURRENT, corrHighBar);
    double corrLow  = iLow(corrSymbol,  PERIOD_CURRENT, corrLowBar);

    result.primaryHigh = primarySwingHigh;
    result.primaryLow  = primarySwingLow;
    result.corrHigh    = corrHigh;
    result.corrLow     = corrLow;

    // ── Now compare with CURRENT price action ──────────────────────
    double currentPrimaryHigh = iHigh(primarySymbol, PERIOD_CURRENT, 1);
    double currentPrimaryLow  = iLow(primarySymbol,  PERIOD_CURRENT, 1);
    double currentCorrHigh    = iHigh(corrSymbol,    PERIOD_CURRENT, 1);
    double currentCorrLow     = iLow(corrSymbol,     PERIOD_CURRENT, 1);

    // ── BEARISH SMT ───────────────────────────────────────────────
    // Primary makes a HIGHER HIGH → correlated FAILS to make higher high
    // This means the move is not confirmed → manipulation → bearish reversal
    bool primaryMakesHigherHigh = currentPrimaryHigh > primarySwingHigh;
    bool corrFailsHigherHigh    = currentCorrHigh < corrHigh - SMTDivThreshold;

    if(primaryMakesHigherHigh && corrFailsHigherHigh)
    {
        result.bearish     = true;
        result.description = StringFormat(
            "BEARISH SMT | %s HH: %.5f | %s Failed: %.5f (div: %.5f)",
            primarySymbol, currentPrimaryHigh,
            corrSymbol,    currentCorrHigh,
            currentPrimaryHigh - currentCorrHigh
        );
        Print("PHASE 404 SMT: ", result.description);
    }

    // ── BULLISH SMT ───────────────────────────────────────────────
    // Primary makes a LOWER LOW → correlated FAILS to make lower low
    // This means selling is not confirmed → manipulation → bullish reversal
    bool primaryMakesLowerLow = currentPrimaryLow < primarySwingLow;
    bool corrFailsLowerLow    = currentCorrLow > corrLow + SMTDivThreshold;

    if(primaryMakesLowerLow && corrFailsLowerLow)
    {
        result.bullish     = true;
        result.description = StringFormat(
            "BULLISH SMT | %s LL: %.5f | %s Failed: %.5f (div: %.5f)",
            primarySymbol, currentPrimaryLow,
            corrSymbol,    currentCorrLow,
            currentCorrLow - currentPrimaryLow
        );
        Print("PHASE 404 SMT: ", result.description);
    }

    return result;
}

//+------------------------------------------------------------------+
//| SMT CONFLUENCE CHECK — integrate with CheckEntrySignal()         |
//|                                                                   |
//| USAGE in PHASE404_EA.mq5 CheckEntrySignal():                     |
//|                                                                   |
//|   SMTResult smt = DetectSMTDivergence(_Symbol,                   |
//|                       SMTCorrelatedPair, SMTLookback);           |
//|                                                                   |
//|   // Add to longCondition:                                        |
//|   bool smtOkLong  = !UseSMTFilter || smt.bullish;               |
//|                                                                   |
//|   // Add to shortCondition:                                       |
//|   bool smtOkShort = !UseSMTFilter || smt.bearish;               |
//|                                                                   |
//|   bool longCondition  = ... && smtOkLong;                        |
//|   bool shortCondition = ... && smtOkShort;                       |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| SMT CHART DRAWING — draw divergence lines on chart               |
//+------------------------------------------------------------------+
void DrawSMTDivergence(SMTResult &smt, string objPrefix)
{
    if(!smt.bullish && !smt.bearish) return;

    string name  = objPrefix + "SMT_" + IntegerToString(TimeCurrent());
    color  col   = smt.bullish ? clrAqua : clrOrangeRed;
    string label = smt.bullish ? "SMT ↑" : "SMT ↓";

    // Draw arrow at the divergence point
    ObjectCreate(0, name + "_arrow", OBJ_ARROW_CHECK, 0,
                 iTime(_Symbol, PERIOD_CURRENT, 1),
                 smt.bullish ? iLow(_Symbol, PERIOD_CURRENT, 1)
                             : iHigh(_Symbol, PERIOD_CURRENT, 1));
    ObjectSetInteger(0, name + "_arrow", OBJPROP_COLOR, col);
    ObjectSetInteger(0, name + "_arrow", OBJPROP_WIDTH, 2);

    // Draw label
    ObjectCreate(0, name + "_label", OBJ_TEXT, 0,
                 iTime(_Symbol, PERIOD_CURRENT, 1),
                 smt.bullish ? iLow(_Symbol, PERIOD_CURRENT, 1) - 10 * _Point
                             : iHigh(_Symbol, PERIOD_CURRENT, 1) + 10 * _Point);
    ObjectSetString(0,  name + "_label", OBJPROP_TEXT, label);
    ObjectSetInteger(0, name + "_label", OBJPROP_COLOR, col);
    ObjectSetInteger(0, name + "_label", OBJPROP_FONTSIZE, 9);
}

//+------------------------------------------------------------------+
//| SMT ALERT CONDITIONS                                              |
//+------------------------------------------------------------------+
void SendSMTAlert(SMTResult &smt, string symbol)
{
    if(smt.bullish)
    {
        string msg = "PHASE 404 SMT BULLISH | " + symbol +
                     " | " + smt.description;
        Alert(msg);
        SendNotification(msg);
    }
    if(smt.bearish)
    {
        string msg = "PHASE 404 SMT BEARISH | " + symbol +
                     " | " + smt.description;
        Alert(msg);
        SendNotification(msg);
    }
}

//+------------------------------------------------------------------+
//| COMMON CORRELATED PAIR REFERENCE                                  |
//+------------------------------------------------------------------+
//
//  FOREX (Positive Correlation — move together):
//    EURUSD  ↔  GBPUSD    (Both vs USD, ~0.85 correlation)
//    EURUSD  ↔  AUDUSD    (Risk-on pairs)
//    USDCHF  ↔  USDJPY    (Both USD strength plays)
//
//  FOREX (Negative Correlation — move opposite):
//    EURUSD  ↔  USDCHF    (~-0.90 correlation)
//    GBPUSD  ↔  USDCAD
//
//  INDICES:
//    US30    ↔  US500     (Dow vs S&P)
//    NAS100  ↔  US500     (Nasdaq vs S&P)
//
//  COMMODITIES:
//    XAUUSD  ↔  XAGUSD    (Gold vs Silver)
//    XAUUSD  ↔  USOIL     (Gold vs Oil — loose)
//
//  CRYPTO:
//    BTCUSD  ↔  ETHUSD
//    BTCUSD  ↔  SOLUSD
//
//  TIP: Use SMT on pairs where correlation > 0.80 for best results
//+------------------------------------------------------------------+
