# Phase 1 Roadmap: MT5 Automated Execution Engine

## Objective
Build a reliable, configurable MT5 execution engine for the pullback strategy using:
- EMA(21)
- Fibonacci retracement zone (50% to 61.8%)
- Stochastic (5,3,3)

Phase 1 target is execution reliability, not strategy perfection.  
Only core signal evaluation, order execution, and basic risk controls are in scope.

## Scope Guardrails (Non-Negotiable)

### In Scope
- Single symbol, single timeframe, single chart instance
- Market orders only
- Closed-candle signal evaluation (`shift=1`)
- Configurable inputs for indicators and risk settings
- Basic trade validation (spread, cooldown, max trades, margin, permissions)
- Basic stop loss and take profit modes
- Logging for decisions and order outcomes
- Restart-safe minimal state persistence

### Out of Scope (Phase 1)
- Multi-symbol scanning or portfolio engine
- Session filters or news filters
- AI/ML optimization or adaptive systems
- Advanced trade management (partial scaling, trailing frameworks)
- Strategy stacking and routing
- Cross-chart communication
- Over-abstracted frameworks

## Build Principles (No Overengineering)
- Keep modules small and single-purpose.
- Use simple interfaces with plain structs/enums where possible.
- Prefer deterministic logic over "smart" dynamic behavior.
- Add only what is needed for Phase 1 pass criteria.
- If a feature does not unblock signal -> execution -> tracking, postpone it.

## Target Architecture (Phase 1)
- `Config`: all inputs and validation limits
- `IndicatorEngine`: EMA, Stochastic, swing points, Fib levels
- `SignalEngine`: trend + retracement + hook confirmation
- `RiskEngine`: lot sizing, SL/TP generation, rule precedence
- `ExecutionEngine`: pre-trade checks, order send, retry policy
- `StateStore`: last processed bar, cooldown, signal/trade dedupe markers
- `Logger`: structured logs for accept/reject/execute outcomes
- `Main EA flow`: orchestrates `OnInit`, `OnTick`, and trade event handling

## Compile-Once Implementation Strategy
To minimize repeated compile cycles before testing:

1. Define all module interfaces and data contracts first.
2. Build all module files with stub-safe methods that return deterministic defaults.
3. Integrate incrementally without running strategy tests.
4. Add a final integration pass and compile once at the end of implementation.
5. Start backtest/forward test only after that final compile is clean.

Notes:
- Static checks and code review happen throughout.
- Functional validation starts after the single final compile.

## Weekly Implementation Plan

## Week 1 - Scaffolding and Contracts
Deliverable: complete project skeleton with compile-safe placeholders.

- Create folder structure and file naming conventions.
- Define shared types:
  - `SignalContext`, `TradeContext`, `RiskContext`, `EngineState`
  - enums for direction, signal status, reject reasons
- Define module interfaces (methods, inputs, outputs, error return style).
- Define config/input map with defaults and ranges.
- Implement logging utility and log format conventions.
- Implement state persistence keys/schema (Global Variables or file-backed).
- Add placeholder method bodies for all modules (deterministic no-op returns).

Acceptance for week:
- No unresolved references.
- All modules linked by interface.
- No strategy execution logic active yet.

## Week 2 - Core Logic Implementation
Deliverable: full signal, risk, and validation logic implemented behind interfaces.

- Implement indicator retrieval and caching for closed candle (`shift=1`).
- Implement swing detection (choose one for Phase 1: Fractal-based).
- Implement Fibonacci anchor and zone calculation with tolerance settings.
- Implement trend rules and stochastic hook rules exactly as documented.
- Implement risk precedence:
  - lot sizing: risk% or fixed lot
  - SL: ATR or fixed
  - TP: RR-derived or fixed
- Implement pre-trade checks:
  - spread, cooldown, max open trades, permissions, margin
- Implement duplicate-entry prevention (one trade per signal candle).

Acceptance for week:
- All core algorithms complete.
- No temporary TODO branches in runtime path.
- Logic ready for orchestration.

## Week 3 - Orchestration and Order Lifecycle
Deliverable: end-to-end execution path wired from signal to order confirmation.

- Implement `OnInit` initialization and dependency wiring.
- Implement new-bar detection in `OnTick`.
- Evaluate signals once per closed bar only.
- Implement order request creation and send flow.
- Implement retry policy for transient errors only:
  - requote, trade context busy, timeout
  - max 2 to 3 retries, 250 to 500ms delay
- Enforce slippage/deviation and reject over-limit executions.
- Store and recover minimal persistent state after restart.
- Finalize execution logs for both success and rejection paths.

Acceptance for week:
- Full pipeline complete from bar close to tracked trade.
- Restart recovery paths implemented.
- No out-of-scope features introduced.

## Week 4 - Stabilization, Final Compile, and Test Readiness
Deliverable: freeze implementation, compile once, then begin testing.

- Run implementation freeze checklist:
  - no new features
  - no architecture expansion
  - no premature optimization
- Perform one final integration review against scope guardrails.
- Execute single full compile (first compile intended for test phase).
- Resolve compile errors only (no feature additions).
- Generate test checklist and runbook:
  - backtest setup (H1/H4, selected symbols, period)
  - forward test setup (demo account, monitoring metrics)
  - pass/fail criteria and stop conditions

Acceptance for week:
- Exactly one pre-test compile cycle in this phase plan.
- Build is clean and test runbook is ready.
- Phase 1 implementation marked complete.

## Definition of Done (Phase 1)
- EA executes deterministic closed-candle logic only.
- All required risk and validation controls function.
- No duplicate entries on same signal candle.
- No order spam or execution crash loops.
- Logs clearly explain every trade action and rejection reason.
- Restart does not trigger duplicate trades.
- Phase 1 remains single-symbol/single-timeframe and in scope.

## Anti-Scope-Creep Checklist (Use Weekly)
- Does this change directly improve signal evaluation, execution, or risk safety?
- Is this required for Phase 1 acceptance criteria?
- Can this be postponed to Phase 2 without breaking reliability?
- Are we adding abstraction without immediate need?
- Are we adding optional intelligence not required now?

If any answer indicates expansion beyond core execution reliability, defer it.

## Detailed TODO Breakdown (Week 1 to Week 4)

Use this as your execution checklist. Keep each TODO small and finish in order.

## Week 1 TODOs - Scaffolding and Contracts

- [ ] Create base folders (`Experts/GRTC`, `Include/GRTC`, module subfolders).
- [ ] Create empty module files for config, indicators, signals, risk, execution, state, logging.
- [ ] Define shared enums:
  - [ ] `TradeDirection`
  - [ ] `SignalStatus`
  - [ ] `RejectReason`
- [ ] Define shared structs:
  - [ ] `SignalContext`
  - [ ] `RiskContext`
  - [ ] `TradeContext`
  - [ ] `EngineState`
- [ ] Define config/input variables and defaults:
  - [ ] indicator settings
  - [ ] risk settings
  - [ ] execution safety settings
- [ ] Write interface signatures for each module (function prototypes only).
- [ ] Implement minimal placeholder bodies returning deterministic defaults.
- [ ] Add centralized logger method signatures and log level enum.
- [ ] Define state keys for persistence (bar time, last signal candle, cooldown end).
- [ ] Wire modules in main EA file with initialization order only.
- [ ] Run static review for unresolved references.
- [ ] Scope check: confirm no strategy extras were introduced.

Week 1 done when:
- All files exist and link correctly.
- Main EA can call each module interface.
- No feature logic beyond placeholders.

## Week 2 TODOs - Core Signal and Risk Logic

- [ ] Implement EMA retrieval for `shift=1`.
- [ ] Implement Stochastic retrieval for `shift=1` and `shift=2`.
- [ ] Implement EMA slope calculation formula and threshold comparison.
- [ ] Implement trend confirmation (long/short rules).
- [ ] Implement stochastic hook logic:
  - [ ] `%K[2] < %D[2]`
  - [ ] `%K[1] > %D[1]`
  - [ ] oversold/overbought check
  - [ ] optional hook delta threshold
- [ ] Implement Fractal-based swing detection (Phase 1 selected method).
- [ ] Implement swing validity filter (min distance in pips or ATR).
- [ ] Implement Fib anchor selection from latest confirmed swings.
- [ ] Implement Fib zone check (50% to 61.8% plus tolerance).
- [ ] Implement EMA proximity threshold check.
- [ ] Combine all into final signal decision function.
- [ ] Implement risk sizing switch:
  - [ ] fixed lot mode
  - [ ] risk percent mode
- [ ] Implement SL precedence:
  - [ ] ATR SL when enabled
  - [ ] fixed SL fallback
- [ ] Implement TP precedence:
  - [ ] RR-derived TP when enabled
  - [ ] fixed TP fallback
- [ ] Unit-check all calculations (points/pips/price normalization).
- [ ] Scope check: no new filters, no session/news logic.

Week 2 done when:
- Signal decision and risk outputs are fully deterministic.
- All precedence rules are implemented exactly once, centrally.

## Week 3 TODOs - Orchestration and Execution Lifecycle

- [ ] Implement `OnInit`:
  - [ ] load config
  - [ ] initialize modules
  - [ ] recover persisted state
- [ ] Implement new-bar detection utility.
- [ ] Implement `OnTick` orchestration:
  - [ ] return early if no new bar
  - [ ] evaluate signal once per closed bar
  - [ ] reject if already traded same signal candle
- [ ] Implement pre-trade validation pipeline:
  - [ ] trading permission mode
  - [ ] spread limit
  - [ ] cooldown
  - [ ] max open trades
  - [ ] margin check
- [ ] Build order request from `TradeContext`.
- [ ] Implement send + response handler.
- [ ] Implement retry logic for transient failures only:
  - [ ] requote
  - [ ] trade context busy
  - [ ] timeout
- [ ] Implement retry limits and delay.
- [ ] Enforce deviation/slippage rejection.
- [ ] Persist execution metadata after order success.
- [ ] Persist last processed bar time and last signal candle.
- [ ] Add reject logging with explicit reason code.
- [ ] Add success logging with ticket, price, SL, TP.
- [ ] Scope check: no partial scaling/trailing/advanced management.

Week 3 done when:
- End-to-end signal -> validation -> order -> state update path works.
- Duplicate order prevention is active and tested logically.

## Week 4 TODOs - Freeze, Compile Once, Test Readiness

- [ ] Freeze feature development (bug fixes only).
- [ ] Run anti-scope-creep checklist and remove non-essential additions.
- [ ] Verify all inputs have safe defaults and documented ranges.
- [ ] Verify logs exist for every reject path and execution path.
- [ ] Verify restart safety for dedupe and cooldown state.
- [ ] Perform one final code walk-through for deterministic behavior.
- [ ] Execute single full compile for pre-test build.
- [ ] Fix compile issues only; no feature work.
- [ ] Prepare backtest runbook:
  - [ ] symbols and timeframe matrix
  - [ ] test period
  - [ ] metrics to record
- [ ] Prepare forward test runbook:
  - [ ] demo account setup
  - [ ] monitoring checklist
  - [ ] failure escalation rules
- [ ] Confirm Definition of Done checklist is satisfied.

Week 4 done when:
- Build compiles cleanly.
- Test runbooks are ready.
- Phase 1 is complete and stable for testing.

## Suggested Execution Rhythm (Daily)

- Start of day:
  - [ ] pick 3 to 6 TODOs from current week only
  - [ ] confirm each TODO is in scope
- End of day:
  - [ ] mark completed TODOs
  - [ ] add blocker notes
  - [ ] add only next-step TODOs (no future-phase items)

Keep the workflow strict: complete current week before starting next week.

## Current Progress Snapshot

### Week 1 Status
- [x] Base module structure created
- [x] Shared enums and structs created
- [x] Config model and validation scaffold created
- [x] Logger scaffold created
- [x] State persistence scaffold created
- [x] Indicator/Signal/Risk/Execution module placeholders created
- [x] Main EA orchestration scaffold wired (`OnInit`, `OnTick`, `OnDeinit`)
- [x] Deterministic non-trading placeholder flow active
- [x] No unresolved references or linter issues in edited files

### Next Immediate Step
Start Week 2 TODOs by replacing placeholder signal logic with concrete EMA/Stochastic/Fractal/Fib calculations while keeping execution send disabled until Week 3.

### Week 2 Progress
- [x] EMA and Stochastic closed-candle reads (`shift=1`, `shift=2`) implemented
- [x] EMA slope and trend checks implemented
- [x] Stochastic hook rules implemented (+ optional delta filter)
- [x] Fractal-based swing detection wired for Fib anchors
- [x] Fib zone + tolerance and EMA proximity checks implemented
- [x] Signal engine now returns deterministic buy/sell/reject decisions
- [x] Risk precedence scaffold implemented (risk% vs fixed lot, RR vs fixed TP)
- [x] Pre-trade validations expanded (spread, cooldown, duplicate signal, max trades)
- [ ] Keep live order send disabled until Week 3 (still pending by design)
