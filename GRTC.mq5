//+------------------------------------------------------------------+
//|                                                         GRTC.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property strict

#include "Modules/Types.mqh"
#include "Modules/Config.mqh"
#include "Modules/Logger.mqh"
#include "Modules/StateStore.mqh"
#include "Modules/IndicatorEngine.mqh"
#include "Modules/SignalEngine.mqh"
#include "Modules/RiskEngine.mqh"
#include "Modules/ExecutionEngine.mqh"

// Defaults tuned for M1/M5: looser zones and stochastic bands so hooks fire more often.
// For H1/H4, tighten: e.g. EMA 21, FibTol 50-80, EmaProx 80-120, Stoch 20/80.
input int      InpEmaPeriod          = 13;
input int      InpStochKPeriod       = 5;
input int      InpStochDPeriod       = 3;
input int      InpStochSlowing       = 3;
input double   InpStochOversold      = 35.0;
input double   InpStochOverbought    = 65.0;
input double   InpEmaSlopeMin        = 0.0;
input int      InpFibTolerancePoints = 200;
input int      InpEmaProximityPoints = 400;
input bool     InpUseHookDelta       = false;
input double   InpHookMinDelta       = 0.0;
input double   InpFixedLot           = 0.01;
input bool     InpUseRiskPercent     = false;
input double   InpRiskPercent        = 1.00;
input int      InpStopLossPoints     = 120;
input int      InpTakeProfitPoints   = 240;
input bool     InpUseRiskReward      = true;
input double   InpRiskRewardRatio    = 2.00;
input int      InpMaxSpreadPoints    = 55;
input int      InpMaxSlippagePoints  = 10;
input int      InpMaxOpenTrades      = 1;
input int      InpCooldownSeconds    = 60;
input long     InpMagicNumber        = 260511;
input bool     InpAllowBuy           = true;
input bool     InpAllowSell          = true;

ConfigService    g_config_service;
Logger           g_logger;
StateStore       g_state_store;
IndicatorEngine  g_indicator_engine;
SignalEngine     g_signal_engine;
RiskEngine       g_risk_engine;
ExecutionEngine  g_execution_engine;
EngineState      g_state;

bool IsNewBar(datetime &bar_time_out)
  {
   datetime current_bar = iTime(_Symbol, _Period, 0);
   if(current_bar <= 0)
      return false;

   if(current_bar == g_state.last_processed_bar_time)
      return false;

   bar_time_out = current_bar;
   return true;
  }

ConfigModel BuildConfigFromInputs()
  {
   ConfigModel cfg;
   cfg.ema_period          = InpEmaPeriod;
   cfg.stoch_k_period      = InpStochKPeriod;
   cfg.stoch_d_period      = InpStochDPeriod;
   cfg.stoch_slowing       = InpStochSlowing;
   cfg.stoch_oversold_level   = InpStochOversold;
   cfg.stoch_overbought_level = InpStochOverbought;
   cfg.ema_slope_min       = InpEmaSlopeMin;
   cfg.fib_tolerance_points = InpFibTolerancePoints;
   cfg.ema_proximity_points = InpEmaProximityPoints;
   cfg.use_hook_delta      = InpUseHookDelta;
   cfg.hook_min_delta      = InpHookMinDelta;
   cfg.fixed_lot           = InpFixedLot;
   cfg.use_risk_percent    = InpUseRiskPercent;
   cfg.risk_percent        = InpRiskPercent;
   cfg.stop_loss_points    = InpStopLossPoints;
   cfg.take_profit_points  = InpTakeProfitPoints;
   cfg.use_risk_reward     = InpUseRiskReward;
   cfg.risk_reward_ratio   = InpRiskRewardRatio;
   cfg.max_spread_points   = InpMaxSpreadPoints;
   cfg.max_slippage_points = InpMaxSlippagePoints;
   cfg.max_open_trades     = InpMaxOpenTrades;
   cfg.cooldown_seconds    = InpCooldownSeconds;
   cfg.magic_number        = InpMagicNumber;
   cfg.allow_buy           = InpAllowBuy;
   cfg.allow_sell          = InpAllowSell;
   return cfg;
  }

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   ConfigModel cfg = BuildConfigFromInputs();
   g_config_service.Set(cfg);

   string err;
   if(!g_config_service.Validate(err))
     {
      g_logger.Write(LOG_ERROR, "Config validation failed: " + err);
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_state_store.Init(_Symbol, _Period, cfg.magic_number);
   g_state_store.Load(g_state);
   g_logger.Write(LOG_INFO, "EA initialized (week 1 scaffold)");

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   g_state_store.Save(g_state);
   g_logger.Write(LOG_INFO, "EA deinitialized");
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   datetime current_bar_time = 0;
   if(!IsNewBar(current_bar_time))
      return;

   ConfigModel cfg = g_config_service.Get();
   SignalContext signal;
   RiskContext risk;
   TradeContext trade;

   if(!g_indicator_engine.BuildSignalContext(cfg, signal))
     {
      g_logger.Write(LOG_WARN, "Indicator context build failed");
      g_state.last_processed_bar_time = current_bar_time;
      g_state_store.Save(g_state);
      return;
     }

   signal.status = g_signal_engine.Evaluate(cfg, signal);
   g_logger.Write(
      LOG_INFO,
      StringFormat(
         "Signal status=%d dir=%d bar=%I64d trendL=%d trendS=%d hookU=%d hookD=%d fib=%d emaNear=%d k=%.2f d=%.2f emaSlope=%.6f",
         (int)signal.status,
         (int)signal.direction,
         (long)signal.signal_bar_time,
         (int)signal.trend_long_ok,
         (int)signal.trend_short_ok,
         (int)signal.hook_up_ok,
         (int)signal.hook_down_ok,
         (int)signal.in_fib_zone,
         (int)signal.near_ema,
         signal.stoch_k,
         signal.stoch_d,
         signal.ema_slope
      )
   );
   RejectReason reject = g_execution_engine.Validate(cfg, g_state, signal);
   if(reject != REJECT_NONE)
     {
      g_logger.Write(LOG_INFO, StringFormat("Trade rejected, reason=%d", (int)reject));
      g_state.last_processed_bar_time = current_bar_time;
      g_state_store.Save(g_state);
      return;
     }

   if(!g_risk_engine.Build(cfg, signal, risk))
     {
      g_logger.Write(LOG_WARN, "Risk build failed");
      g_state.last_processed_bar_time = current_bar_time;
      g_state_store.Save(g_state);
      return;
     }

   bool exec_ok = g_execution_engine.Execute(cfg, signal, risk, trade);
   if(exec_ok)
     {
      g_state.last_trade_time = TimeCurrent();
      g_state.last_signal_bar_time = signal.signal_bar_time;
      g_state.cooldown_until = g_state.last_trade_time + cfg.cooldown_seconds;
      g_logger.Write(LOG_INFO, StringFormat("Trade executed dir=%d lot=%.2f entry=%.5f sl=%.5f tp=%.5f",
                                            (int)trade.direction, trade.lot_size, trade.entry_price, trade.stop_loss, trade.take_profit));
     }
   else
     {
      g_logger.Write(LOG_WARN, "Order send failed");
     }

   g_state.last_processed_bar_time = current_bar_time;
   g_state_store.Save(g_state);
  }

//+------------------------------------------------------------------+
