//+------------------------------------------------------------------+
//| Module: Signal evaluation (placeholder, week 1)                  |
//+------------------------------------------------------------------+
#ifndef __GRTC_SIGNAL_ENGINE_MQH__
#define __GRTC_SIGNAL_ENGINE_MQH__

#include "Types.mqh"
#include "Config.mqh"

class SignalEngine
  {
public:
   SignalStatus Evaluate(const ConfigModel &cfg, SignalContext &ctx) const
     {
      bool trend_long = (ctx.close_1 > ctx.ema21 && ctx.ema_slope >= cfg.ema_slope_min);
      bool trend_short = (ctx.close_1 < ctx.ema21 && ctx.ema_slope <= -cfg.ema_slope_min);

      bool hook_up = (ctx.stoch_k_prev < ctx.stoch_d_prev &&
                      ctx.stoch_k > ctx.stoch_d &&
                      ctx.stoch_k < cfg.stoch_oversold_level);

      bool hook_down = (ctx.stoch_k_prev > ctx.stoch_d_prev &&
                        ctx.stoch_k < ctx.stoch_d &&
                        ctx.stoch_k > cfg.stoch_overbought_level);

      if(cfg.use_hook_delta)
        {
         hook_up = hook_up && ((ctx.stoch_k - ctx.stoch_k_prev) >= cfg.hook_min_delta);
         hook_down = hook_down && ((ctx.stoch_k_prev - ctx.stoch_k) >= cfg.hook_min_delta);
        }

      bool common_ok = (ctx.in_fib_zone && ctx.near_ema);
      ctx.trend_long_ok = trend_long;
      ctx.trend_short_ok = trend_short;
      ctx.hook_up_ok = hook_up;
      ctx.hook_down_ok = hook_down;

      if(cfg.allow_buy && trend_long && hook_up && common_ok)
        {
         ctx.status = SIGNAL_VALID;
         ctx.direction = DIR_BUY;
         return SIGNAL_VALID;
        }

      if(cfg.allow_sell && trend_short && hook_down && common_ok)
        {
         ctx.status = SIGNAL_VALID;
         ctx.direction = DIR_SELL;
         return SIGNAL_VALID;
        }

      ctx.status = SIGNAL_REJECTED;
      ctx.direction = DIR_NONE;
      return SIGNAL_REJECTED;
     }
  };

#endif
