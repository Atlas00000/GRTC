//+------------------------------------------------------------------+
//| Module: Execution and validation (placeholder, week 1)           |
//+------------------------------------------------------------------+
#ifndef __GRTC_EXECUTION_ENGINE_MQH__
#define __GRTC_EXECUTION_ENGINE_MQH__

#include "Types.mqh"
#include "Config.mqh"
#include <Trade/Trade.mqh>

class ExecutionEngine
  {
public:
   RejectReason Validate(const ConfigModel &cfg, const EngineState &state, const SignalContext &signal) const
     {
      if(signal.status != SIGNAL_VALID)
         return REJECT_SIGNAL_INVALID;

      double spread_points = (SymbolInfoDouble(_Symbol, SYMBOL_ASK) - SymbolInfoDouble(_Symbol, SYMBOL_BID)) / _Point;
      if(spread_points > cfg.max_spread_points)
         return REJECT_SPREAD;

      if((datetime)TimeCurrent() < state.cooldown_until)
         return REJECT_COOLDOWN;

      if(state.last_signal_bar_time == signal.signal_bar_time)
         return REJECT_DUPLICATE_SIGNAL;

      if(signal.direction == DIR_BUY && !cfg.allow_buy)
         return REJECT_PERMISSION;

      if(signal.direction == DIR_SELL && !cfg.allow_sell)
         return REJECT_PERMISSION;

      int open_positions = 0;
      for(int i = PositionsTotal() - 1; i >= 0; --i)
        {
         if(!PositionSelectByTicket(PositionGetTicket(i)))
            continue;
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            PositionGetInteger(POSITION_MAGIC) == cfg.magic_number)
            open_positions++;
        }
      if(open_positions >= cfg.max_open_trades)
         return REJECT_MAX_TRADES;

      double entry = (signal.direction == DIR_BUY)
                     ? SymbolInfoDouble(_Symbol, SYMBOL_ASK)
                     : SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double margin_required = 0.0;
      ENUM_ORDER_TYPE side = (signal.direction == DIR_BUY) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
      if(!OrderCalcMargin(side, _Symbol, 0.01, entry, margin_required))
         return REJECT_MARGIN;
      if(AccountInfoDouble(ACCOUNT_MARGIN_FREE) <= margin_required)
         return REJECT_MARGIN;

      return REJECT_NONE;
     }

   bool Execute(const ConfigModel &cfg, const SignalContext &signal, const RiskContext &risk, TradeContext &trade_out) const
     {
      CTrade trade;
      trade.SetExpertMagicNumber(cfg.magic_number);
      trade.SetDeviationInPoints(cfg.max_slippage_points);

      // Prefer FOK in phase 1.
      trade.SetTypeFilling(ORDER_FILLING_FOK);

      bool sent = false;
      int max_attempts = 3;
      for(int attempt = 1; attempt <= max_attempts; ++attempt)
        {
         if(signal.direction == DIR_BUY)
            sent = trade.Buy(risk.lot_size, _Symbol, 0.0, risk.stop_loss_price, risk.take_profit_price, "GRTC buy");
         else if(signal.direction == DIR_SELL)
            sent = trade.Sell(risk.lot_size, _Symbol, 0.0, risk.stop_loss_price, risk.take_profit_price, "GRTC sell");
         else
            return false;

         if(sent)
            break;

         uint rc = trade.ResultRetcode();
         bool transient = (rc == TRADE_RETCODE_REQUOTE ||
                           rc == TRADE_RETCODE_TIMEOUT ||
                           rc == TRADE_RETCODE_CONNECTION ||
                           rc == TRADE_RETCODE_PRICE_CHANGED ||
                           rc == TRADE_RETCODE_TOO_MANY_REQUESTS ||
                           rc == TRADE_RETCODE_LOCKED);
         if(!transient || attempt == max_attempts)
            break;
         Sleep(300);
        }

      if(!sent)
         return false;

      trade_out.symbol = _Symbol;
      trade_out.timeframe = _Period;
      trade_out.signal_bar_time = signal.signal_bar_time;
      trade_out.direction = signal.direction;
      trade_out.entry_price = trade.ResultPrice();
      trade_out.stop_loss = risk.stop_loss_price;
      trade_out.take_profit = risk.take_profit_price;
      trade_out.lot_size = risk.lot_size;
      return true;
     }
  };

#endif
