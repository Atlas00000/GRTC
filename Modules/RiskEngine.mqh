//+------------------------------------------------------------------+
//| Module: Risk calculations (placeholder, week 1)                  |
//+------------------------------------------------------------------+
#ifndef __GRTC_RISK_ENGINE_MQH__
#define __GRTC_RISK_ENGINE_MQH__

#include "Types.mqh"
#include "Config.mqh"

class RiskEngine
  {
private:
   double ClampLotToSymbol(const double lot) const
     {
      double min_lot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
      double max_lot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
      double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
      if(step <= 0.0)
         return lot;

      double clamped = MathMax(min_lot, MathMin(max_lot, lot));
      int steps = (int)MathFloor((clamped - min_lot) / step);
      return NormalizeDouble(min_lot + steps * step, 2);
     }

public:
   bool Build(const ConfigModel &cfg, const SignalContext &signal, RiskContext &risk) const
     {
      if(signal.direction == DIR_NONE)
         return false;

      double sl_points = (double)cfg.stop_loss_points;
      if(sl_points <= 0.0)
         return false;

      double entry = (signal.direction == DIR_BUY)
                     ? SymbolInfoDouble(_Symbol, SYMBOL_ASK)
                     : SymbolInfoDouble(_Symbol, SYMBOL_BID);

      risk.stop_distance_points = sl_points;
      risk.stop_loss_price = (signal.direction == DIR_BUY)
                             ? entry - sl_points * _Point
                             : entry + sl_points * _Point;

      if(cfg.use_risk_reward)
        {
         double tp_points = sl_points * cfg.risk_reward_ratio;
         risk.take_profit_price = (signal.direction == DIR_BUY)
                                  ? entry + tp_points * _Point
                                  : entry - tp_points * _Point;
        }
      else
        {
         double tp_points = (double)cfg.take_profit_points;
         risk.take_profit_price = (signal.direction == DIR_BUY)
                                  ? entry + tp_points * _Point
                                  : entry - tp_points * _Point;
        }

      if(cfg.use_risk_percent)
        {
         double equity = AccountInfoDouble(ACCOUNT_EQUITY);
         double money_risk = equity * (cfg.risk_percent / 100.0);
         double tick_value = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
         double tick_size = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
         double point_value_per_lot = (tick_size > 0.0) ? (tick_value * _Point / tick_size) : 0.0;
         if(point_value_per_lot <= 0.0)
            return false;
         double raw_lot = money_risk / (sl_points * point_value_per_lot);
         risk.lot_size = ClampLotToSymbol(raw_lot);
        }
      else
        {
         risk.lot_size = ClampLotToSymbol(cfg.fixed_lot);
        }

      return true;
     }
  };

#endif
