//+------------------------------------------------------------------+
//| Module: Runtime configuration                                    |
//+------------------------------------------------------------------+
#ifndef __GRTC_CONFIG_MQH__
#define __GRTC_CONFIG_MQH__

#include "Types.mqh"

struct ConfigModel
  {
   int    ema_period;
   int    stoch_k_period;
   int    stoch_d_period;
   int    stoch_slowing;
   double stoch_oversold_level;
   double stoch_overbought_level;
   double ema_slope_min;
   int    fib_tolerance_points;
   int    ema_proximity_points;
   bool   use_hook_delta;
   double hook_min_delta;
   double fixed_lot;
   bool   use_risk_percent;
   double risk_percent;
   int    stop_loss_points;
   int    take_profit_points;
   bool   use_risk_reward;
   double risk_reward_ratio;
   int    max_spread_points;
   int    max_slippage_points;
   int    max_open_trades;
   int    cooldown_seconds;
   long   magic_number;
   bool   allow_buy;
   bool   allow_sell;
  };

class ConfigService
  {
private:
   ConfigModel m_cfg;

public:
   void Set(const ConfigModel &cfg)
     {
      m_cfg = cfg;
     }

   ConfigModel Get() const
     {
      return m_cfg;
     }

   bool Validate(string &error_out) const
     {
      if(m_cfg.ema_period <= 0)
        {
         error_out = "EMA period must be > 0";
         return false;
        }

      if(m_cfg.fixed_lot <= 0.0)
        {
         error_out = "Fixed lot must be > 0";
         return false;
        }

      if(m_cfg.use_risk_percent && m_cfg.risk_percent <= 0.0)
        {
         error_out = "Risk percent must be > 0 when enabled";
         return false;
        }

      if(m_cfg.fib_tolerance_points < 0 || m_cfg.ema_proximity_points < 0)
        {
         error_out = "Tolerance/proximity points cannot be negative";
         return false;
        }

      if(m_cfg.stoch_oversold_level <= 0.0 || m_cfg.stoch_oversold_level >= 100.0 ||
         m_cfg.stoch_overbought_level <= 0.0 || m_cfg.stoch_overbought_level >= 100.0 ||
         m_cfg.stoch_oversold_level >= m_cfg.stoch_overbought_level)
        {
         error_out = "Stochastic levels must be 0-100 and oversold < overbought";
         return false;
        }

      error_out = "";
      return true;
     }
  };

#endif
