//+------------------------------------------------------------------+
//| Module: Shared types and enums                                   |
//+------------------------------------------------------------------+
#ifndef __GRTC_TYPES_MQH__
#define __GRTC_TYPES_MQH__

enum TradeDirection
  {
   DIR_NONE = 0,
   DIR_BUY  = 1,
   DIR_SELL = -1
  };

enum SignalStatus
  {
   SIGNAL_NONE = 0,
   SIGNAL_VALID = 1,
   SIGNAL_REJECTED = 2
  };

enum RejectReason
  {
   REJECT_NONE = 0,
   REJECT_NO_NEW_BAR = 1,
   REJECT_SIGNAL_INVALID = 2,
   REJECT_COOLDOWN = 3,
   REJECT_SPREAD = 4,
   REJECT_MAX_TRADES = 5,
   REJECT_PERMISSION = 6,
   REJECT_MARGIN = 7,
   REJECT_DUPLICATE_SIGNAL = 8
  };

struct SignalContext
  {
   datetime      signal_bar_time;
   SignalStatus  status;
   TradeDirection direction;
   double        close_1;
   double        high_1;
   double        low_1;
   double        ema21;
   double        ema21_prev;
   double        ema_slope;
   double        fib50;
   double        fib618;
   double        stoch_k;
   double        stoch_d;
   double        stoch_k_prev;
   double        stoch_d_prev;
   bool          in_fib_zone;
   bool          near_ema;
   bool          trend_long_ok;
   bool          trend_short_ok;
   bool          hook_up_ok;
   bool          hook_down_ok;
  };

struct RiskContext
  {
   double lot_size;
   double stop_loss_price;
   double take_profit_price;
   double stop_distance_points;
  };

struct TradeContext
  {
   string         symbol;
   ENUM_TIMEFRAMES timeframe;
   datetime       signal_bar_time;
   TradeDirection direction;
   double         entry_price;
   double         stop_loss;
   double         take_profit;
   double         lot_size;
  };

struct EngineState
  {
   datetime last_processed_bar_time;
   datetime last_signal_bar_time;
   datetime last_trade_time;
   datetime cooldown_until;
  };

#endif
