//+------------------------------------------------------------------+
//| Module: Logging helpers                                          |
//+------------------------------------------------------------------+
#ifndef __GRTC_LOGGER_MQH__
#define __GRTC_LOGGER_MQH__

enum LogLevel
  {
   LOG_INFO = 0,
   LOG_WARN = 1,
   LOG_ERROR = 2
  };

class Logger
  {
private:
   string LevelToText(const LogLevel level) const
     {
      switch(level)
        {
         case LOG_INFO:  return "INFO";
         case LOG_WARN:  return "WARN";
         case LOG_ERROR: return "ERROR";
        }
      return "UNKNOWN";
     }

public:
   void Write(const LogLevel level, const string message) const
     {
      PrintFormat("[GRTC][%s] %s", LevelToText(level), message);
     }
  };

#endif
