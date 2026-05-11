//+------------------------------------------------------------------+
//| Module: Indicator access layer (placeholder, week 1)             |
//+------------------------------------------------------------------+
#ifndef __GRTC_INDICATOR_ENGINE_MQH__
#define __GRTC_INDICATOR_ENGINE_MQH__

#include "Types.mqh"
#include "Config.mqh"

class IndicatorEngine
  {
private:
   bool CopySingle(const int handle, const int buffer, const int shift, double &value_out) const
     {
      double tmp[];
      if(CopyBuffer(handle, buffer, shift, 1, tmp) != 1)
         return false;
      value_out = tmp[0];
      return true;
     }

   bool FindLatestFractal(const bool high_mode, int &shift_out, double &price_out) const
     {
      const int handle = iFractals(_Symbol, _Period);
      if(handle == INVALID_HANDLE)
         return false;

      const int buffer = high_mode ? 0 : 1;
      double values[];
      ArraySetAsSeries(values, true);

      int copied = CopyBuffer(handle, buffer, 0, 300, values);
      if(copied <= 0)
        {
         IndicatorRelease(handle);
         return false;
        }

      for(int i = 2; i < copied; i++)
        {
         if(values[i] != 0.0 && values[i] != EMPTY_VALUE)
           {
            shift_out = i;
            price_out = values[i];
            IndicatorRelease(handle);
            return true;
           }
        }

      IndicatorRelease(handle);
      return false;
     }

public:
   bool BuildSignalContext(const ConfigModel &cfg, SignalContext &ctx) const
     {
      if(cfg.ema_period <= 0)
         return false;

      ctx.signal_bar_time = iTime(_Symbol, _Period, 1);
      ctx.status = SIGNAL_REJECTED;
      ctx.direction = DIR_NONE;
      ctx.close_1 = iClose(_Symbol, _Period, 1);
      ctx.high_1 = iHigh(_Symbol, _Period, 1);
      ctx.low_1 = iLow(_Symbol, _Period, 1);

      const int ema_handle = iMA(_Symbol, _Period, cfg.ema_period, 0, MODE_EMA, PRICE_CLOSE);
      if(ema_handle == INVALID_HANDLE)
         return false;

      if(!CopySingle(ema_handle, 0, 1, ctx.ema21) || !CopySingle(ema_handle, 0, 2, ctx.ema21_prev))
        {
         IndicatorRelease(ema_handle);
         return false;
        }
      IndicatorRelease(ema_handle);
      ctx.ema_slope = ctx.ema21 - ctx.ema21_prev;

      const int stoch_handle = iStochastic(_Symbol, _Period, cfg.stoch_k_period, cfg.stoch_d_period, cfg.stoch_slowing, MODE_SMA, STO_LOWHIGH);
      if(stoch_handle == INVALID_HANDLE)
         return false;

      if(!CopySingle(stoch_handle, 0, 1, ctx.stoch_k) ||
         !CopySingle(stoch_handle, 1, 1, ctx.stoch_d) ||
         !CopySingle(stoch_handle, 0, 2, ctx.stoch_k_prev) ||
         !CopySingle(stoch_handle, 1, 2, ctx.stoch_d_prev))
        {
         IndicatorRelease(stoch_handle);
         return false;
        }
      IndicatorRelease(stoch_handle);

      int swing_high_shift = -1;
      int swing_low_shift = -1;
      double swing_high = 0.0;
      double swing_low = 0.0;
      if(!FindLatestFractal(true, swing_high_shift, swing_high) || !FindLatestFractal(false, swing_low_shift, swing_low))
         return false;

      bool up_context = (ctx.close_1 > ctx.ema21);
      double range = MathAbs(swing_high - swing_low);
      if(range <= 0.0)
         return false;

      if(up_context)
        {
         ctx.fib50 = swing_high - range * 0.500;
         ctx.fib618 = swing_high - range * 0.618;
        }
      else
        {
         ctx.fib50 = swing_low + range * 0.500;
         ctx.fib618 = swing_low + range * 0.618;
        }

      double tolerance = cfg.fib_tolerance_points * _Point;
      double zone_low = MathMin(ctx.fib50, ctx.fib618) - tolerance;
      double zone_high = MathMax(ctx.fib50, ctx.fib618) + tolerance;
      ctx.in_fib_zone = (ctx.low_1 <= zone_high && ctx.high_1 >= zone_low);

      double ema_distance = MathAbs(ctx.close_1 - ctx.ema21);
      ctx.near_ema = (ema_distance <= cfg.ema_proximity_points * _Point);
      ctx.trend_long_ok = false;
      ctx.trend_short_ok = false;
      ctx.hook_up_ok = false;
      ctx.hook_down_ok = false;

      return true;
     }
  };

#endif
