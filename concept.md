We are building an MT5 Expert Advisor (EA) centred around the following trading concept and system architecture:
[The Pullback Entry Stack (Trend Traders' Favourite)
Indicators: EMA (21) + Fibonacci Retracement + Stochastic (5,3,3)
How it works:
EMA 21 defines current trend
Draw Fibonacci from last swing low to high (in uptrend)
Wait for price to pull back to 50%–61.8% Fib zone, ideally near EMA 21
Stochastic in oversold territory (<20) and hooking up triggers entry
Entry logic: Uptrend confirmed via EMA 21 → Price retraces to 50–61.8% Fib AND EMA 21 zone → Stochastic hooks up from below 20 → Long entry, stop below 78.6% Fib
Why it works: Fibonacci 61.8% (Golden Ratio) is widely watched. When it coincides with a dynamic MA level AND a momentum reversal signal, the probability of a successful pullback entry is significantly higher.
Best on: 1H–4H | Forex, indices, commodities Weakness: Manual Fibonacci drawing is subjective; works poorly if trend is weak

]
Current Development Scope (Phase 1):
The focus right now is strictly on building the automated execution engine based on the selected indicators and signal logic. We are intentionally keeping the system lightweight and modular at this stage.
Important:
Do NOT introduce advanced filtering, AI layers, session filters, portfolio management, adaptive optimisation, or overengineered logic yet.
Do NOT add unnecessary complexity outside the core execution workflow.
The goal is simply to automate trade execution reliably using the selected indicators and trading conditions.
Core Objective:
Build a configurable execution engine capable of:
Reading indicator values and market conditions in real time
Evaluating entry conditions
Executing buy/sell trades automatically
Managing basic trade risk
Providing clean parameter configuration for optimization and future scaling
Execution Engine Requirements:
Configurable indicator inputs
Configurable entry conditions
Buy/sell execution logic
Support for market orders initially
Clean order validation before execution
Low-latency and lightweight processing
Modular architecture for future expansion
Basic Risk Management & Position Sizing:
Include foundational risk and trade management features only, such as the following:
Fixed lot size input
Optional risk-based position sizing (% (risk per trade)
Stop Loss (fixed points/pips or ATR-based if applicable)
Take Profit configuration
Risk-to-reward ratio support
Maximum spread filter
Slippage control
Maximum simultaneous open trades
Basic cooldown between trades
Magic number management
Equity/balance safety checks
Configurable trading permissions (buy only / sell only / both)
One Symbol vs Multi-Symbol
Use:
Single symbol
Single timeframe
Based strictly on the current chart
This is the correct decision for Phase 1.
Benefits:
Simpler execution flow
Easier debugging
Lower CPU usage
Cleaner state management
More reliable order tracking
Avoids synchronization complexity
Architecture assumption:
One EA instance per chart
One symbol context
One timeframe context
Avoid for now:
multi-symbol scanning
centralized portfolio engine
cross-chart communication
symbol routing
correlation logic
Future extensibility:
Your modular structure should still isolate the following:
signal engine
execution engine
risk engine
This makes future multi-symbol expansion possible without rewriting the core.
The EA should:
Be modular and extensible
Use clean separation of concerns
Support future integration of:
filters
session logic
AI optimization
volatility layers
portfolio controls
advanced trade management
multi-strategy routing
Architecture Goals:
Clean and maintainable codebase
Production-style folder structure
Clear module responsibilities
Configurable engine design
Scalable architecture without premature complexity
High execution reliability
Easy debugging and testing
Suggested Focus Areas:
Signal evaluation pipeline
Indicator management system
Trade execution module
Risk management module
Position sizing engine
Configuration/input management
Logging and debugging utilities
State and trade tracking
What I need from you:
Design the execution engine architecture
Define module responsibilities and execution workflow
Recommend an MT5 production-grade folder structure
Suggest industry best practices for EA development
Keep implementation practical, scalable, and efficient
Avoid unnecessary abstraction or feature creep
Prioritize configurability, maintainability, and execution reliability
The current objective is NOT strategy perfection or advanced intelligence.
The objective is building a strong, configurable execution foundation first.


Gap answered; 
Entry rules precision
Define “trend confirmation” mathematically:
Long trend:
Close[1] > EMA21[1]
EMA21 slope > minimum threshold
Optional: EMA21[1] > EMA21[2]
Short trend:
Close[1] < EMA21[1]
EMA21 slope < negative threshold
Define “Stochastic hooking up” precisely:
%K[2] < %D[2]
%K[1] > %D[1]
%K[1] < 20
Optional momentum strength:
(%K[1] - %K[2]) >= HookMinDelta
Define Fib-zone tolerance numerically:
Allow configurable tolerance:
Example:
FibTolerancePips = 5
or % tolerance
Valid long retracement zone:
PriceLow <= Fib61.8 + tolerance
PriceHigh >= Fib50 - tolerance
Define EMA proximity logic:
abs(Close[1] - EMA21[1]) <= EMAProximityThreshold
Define candle confirmation:
Entry only valid if all conditions align on same closed candle.
Swing detection for Fibonacci
Replace manual drawing with deterministic swing logic.
Recommended Phase 1 implementation:
Fractal-based swing detection
Swing high:
High[n] > High[n-1], High[n-2], High[n+1], High[n+2]
Swing low:
Low[n] < Low[n-1], Low[n-2], Low[n+1], Low[n+2]
Alternative:
Lightweight ZigZag logic
Configurable:
Depth
Deviation
Backstep
Define Fib anchor selection:
Uptrend:
Latest confirmed swing low → latest confirmed swing high
Downtrend:
Latest confirmed swing high → latest confirmed swing low
Define swing validity:
Minimum swing distance in ATR or pips
Ignore micro-swings/noise
Persist latest valid swing structure for stable calculations.
Time-of-check / time-of-trade behavior
Strong recommendation for Phase 1:
Closed candle only evaluation.
Execution sequence:
Detect new bar
Read completed candle data
Evaluate signals once
Execute at next tick after validation
Benefits:
Eliminates repaint-like behavior
Prevents intrabar signal flickering
Improves backtest consistency
Easier debugging
Explicitly document:
Indicators are evaluated using shift=1.
No intrabar signal recalculation in Phase 1.
Optional future expansion:
Intrabar confirmation mode.
Order lifecycle policy
Define execution workflow clearly:
Validate trade permissions
Validate spread
Validate cooldown
Validate max trades
Validate margin
Submit order
Confirm execution result
Retry policy:
Retry only transient failures:
requote
trade context busy
timeout
Max retries:
2–3 attempts
Retry delay:
250–500ms
Broker error handling:
Log:
retcode
broker message
symbol
requested price
execution price
Slippage handling:
Reject trades exceeding configured deviation.
Partial fill policy:
For Phase 1:
Prefer Fill-Or-Kill (FOK)
Reject partial fills for simplicity
Duplicate prevention:
Prevent multiple entries on same signal candle.
Order tracking:
Store:
ticket
entry time
signal candle time
SL/TP values
direction
Risk precedence
Define explicit hierarchy to avoid conflicts.
Recommended precedence:
Position sizing:
If UseRiskPercent = true
Calculate lot size from SL distance
Else
Use fixed lot size
Stop loss precedence:
If UseATRStop = true
ATR stop overrides fixed pip stop
Else
Use fixed stop
Take profit precedence:
If UseRiskReward = true
TP derived from SL × RR
Else
Use fixed TP
Trade block precedence:
Hard safety checks override everything:
max spread
equity protection
max trades
cooldown
broker restrictions
Document all precedence rules centrally in config documentation.
State model
Define exactly what survives between ticks and restarts.
Runtime state:
Current trend context
Latest swing structure
Current Fib levels
Last processed candle time
Active signal state
Persistent state:
Last trade timestamp
Cooldown expiration
Last signal candle
Open trade metadata
Recovery state after terminal restart
Recommended persistence methods:
MT5 Global Variables
File-based lightweight state storage
Prevent duplicate execution after restart:
Persist last processed bar time.
Define trade context object:
Symbol
Timeframe
Direction
Entry reason
Risk parameters
Signal snapshot
Test / validation plan
Minimum backtest requirements:
At least:
3–5 years data
multiple market regimes
trending + ranging periods
Instruments:
Minimum:
EURUSD
XAUUSD
NAS100
Optional:
GBPJPY
US30
Timeframes:
H1 and H4 only initially.
Backtest checklist:
No duplicate trades
Correct Fib placement
Correct stochastic hook detection
SL/TP placement accuracy
Cooldown functioning
Spread filter functioning
Risk sizing accuracy
Restart recovery validation
Forward test requirements:
Demo account
Minimum:
2–4 weeks
Monitor:
execution latency
slippage
broker behavior
missed trades
Logging validation:
Every rejected trade must have reason logged.
Pass/fail criteria example:
No execution crashes
No invalid order spam
No repeated entries on same candle
Stable memory/CPU usage
Consistent trade replication between backtest and forward test
Production readiness gate:
Only move to Phase 2 after:
stable execution
deterministic behavior
reproducible test results
reliable order management.