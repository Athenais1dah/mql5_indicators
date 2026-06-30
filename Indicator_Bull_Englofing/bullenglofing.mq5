//+------------------------------------------------------------------+
//|                                                bullenglofing.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2


#property indicator_label1  "Englobante Haussière"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrLime
#property indicator_width1  2


#property indicator_label2  "Englobante Baissière"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrRed
#property indicator_width2  2

   double BufBuy[];
   double BufSell[];
   
   datetime lastAlertTime =0;
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- indicator buffers mapping
   SetIndexBuffer(0, BufBuy, INDICATOR_DATA);
   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);

   SetIndexBuffer(1, BufSell, INDICATOR_DATA);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
 
//---
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int32_t rates_total,
                const int32_t prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int32_t &spread[])
  {
  //nombre total de bougie sur le graphique
   if(rates_total < 3) return 0;

  
   int start = prev_calculated;
   if(start < 2) start = 2; 
   else start--; 
  
  
   for(int i = start; i < rates_total; i++)
   {
      BufBuy[i] = 0.0;
      BufSell[i] = 0.0;


      
      double open1  = open[i-1];
      double close1 = close[i-1];
      double high1  = high[i-1];
      double low1   = low[i-1];

      double open2  = open[i-2];
      double close2 = close[i-2];
      
      bool prev_is_bearish = close2 < open2;
      bool prev_is_bullish = close2 > open2; 
      bool curr_is_bullish = close1 > open1; 
      bool curr_is_bearish = close1 < open1;
//---


      bool bullish_engulfing = prev_is_bearish && curr_is_bullish &&
                               (close1 > open2) && (open1 <= close2);

      if(bullish_engulfing)
      {
         
         BufBuy[i-1] = low1 - (10 * _Point);

         if(i == rates_total - 1 && time[i] != lastAlertTime)
         {
            Alert("ACHAT : Englobante Haussière sur ", _Symbol, " (", EnumToString(_Period), ")");
            lastAlertTime = time[i];
         }
      }
      
      bool bearish_engulfing = prev_is_bullish && curr_is_bearish &&
                               (close1 < open2) && (open1 >= close2);

      if(bearish_engulfing)
      {
         BufSell[i-1] = high1 + (10 * _Point);

         if(i == rates_total - 1 && time[i] != lastAlertTime)
         {
            Alert("VENTE : Englobante Baissière sur ", _Symbol, " (", EnumToString(_Period), ")");
            lastAlertTime = time[i];
         }
      }
   }

//--- return value of prev_calculated for next call
   return(rates_total);
  }


