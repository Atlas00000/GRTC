//+------------------------------------------------------------------+
//| Module: Minimal persistent state                                 |
//+------------------------------------------------------------------+
#ifndef __GRTC_STATE_STORE_MQH__
#define __GRTC_STATE_STORE_MQH__

#include "Types.mqh"

class StateStore
  {
private:
   string m_prefix;

   string Key(const string suffix) const
     {
      return m_prefix + "_" + suffix;
     }

public:
   void Init(const string symbol, const ENUM_TIMEFRAMES tf, const long magic)
     {
      m_prefix = StringFormat("GRTC_%s_%d_%I64d", symbol, (int)tf, magic);
     }

   void Load(EngineState &state) const
     {
      state.last_processed_bar_time = (datetime)GlobalVariableGet(Key("last_bar"));
      state.last_signal_bar_time    = (datetime)GlobalVariableGet(Key("last_signal_bar"));
      state.last_trade_time         = (datetime)GlobalVariableGet(Key("last_trade_time"));
      state.cooldown_until          = (datetime)GlobalVariableGet(Key("cooldown_until"));
     }

   void Save(const EngineState &state) const
     {
      GlobalVariableSet(Key("last_bar"),        (double)state.last_processed_bar_time);
      GlobalVariableSet(Key("last_signal_bar"), (double)state.last_signal_bar_time);
      GlobalVariableSet(Key("last_trade_time"), (double)state.last_trade_time);
      GlobalVariableSet(Key("cooldown_until"),  (double)state.cooldown_until);
     }
  };

#endif
