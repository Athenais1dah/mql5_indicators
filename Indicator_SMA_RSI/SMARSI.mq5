//+------------------------------------------------------------------+
//|                                                       SMARSI.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   3

//--- 1. Configuration de la ligne SMA 21
#property indicator_label1  "SMA 21"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  1

//--- 2. Configuration de la flèche d'Achat (Verte)
#property indicator_label2  "Achat"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrGreen
#property indicator_width2  2

//--- 3. Configuration de la flèche de Vente (Rouge)
#property indicator_label3  "Vente"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrRed
#property indicator_width3  2

//--- Paramètres modifiables par l'utilisateur
input int InpSMAPeriod = 21;      // Période de la SMA
input int InpRSIPeriod = 14;      // Période du RSI
input int InpRSILow    = 30;      // Niveau Bas RSI (Achat)
input int InpRSIHigh   = 70;      // Niveau Haut RSI (Vente)

//--- Tableaux (Buffers) pour stocker les données
double buf_SMA[];
double buf_Buy[];
double buf_Sell[];
double buf_RSI[]; // Buffer caché pour stocker les calculs du RSI

//--- Handles (Identifiants) pour les indicateurs intégrés
int h_sma;
int h_rsi;

//+------------------------------------------------------------------+
//| Fonction d'initialisation                                        |
//+------------------------------------------------------------------+
int OnInit()
{
   // 1. Liaison des tableaux aux affichages du graphique
   SetIndexBuffer(0, buf_SMA, INDICATOR_DATA);
   
   SetIndexBuffer(1, buf_Buy, INDICATOR_DATA);
   PlotIndexSetInteger(1, PLOT_ARROW, 233); // Code 233 = Flèche vers le haut
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0); // Ne rien dessiner si la valeur est 0
   
   SetIndexBuffer(2, buf_Sell, INDICATOR_DATA);
   PlotIndexSetInteger(2, PLOT_ARROW, 234); // Code 234 = Flèche vers le bas
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, 0.0);
   
   // Buffer 3 est utilisé uniquement pour les calculs (pas affiché sur le graphique)
   SetIndexBuffer(3, buf_RSI, INDICATOR_CALCULATIONS);

   // 2. Initialisation des Handles (Moteurs de calcul MQL5)
   h_sma = iMA(_Symbol, _Period, InpSMAPeriod, 0, MODE_SMA, PRICE_CLOSE);
   h_rsi = iRSI(_Symbol, _Period, InpRSIPeriod, PRICE_CLOSE);

   if(h_sma == INVALID_HANDLE || h_rsi == INVALID_HANDLE)
   {
      Print("Erreur de chargement des indicateurs SMA ou RSI.");
      return(INIT_FAILED);
   }

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Libération de la mémoire à la fermeture de l'indicateur          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_sma);
   IndicatorRelease(h_rsi);
}

//+------------------------------------------------------------------+
//| Fonction Principale de Calcul                                    |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   // Vérifier s'il y a assez de bougies pour calculer la SMA 21
   if(rates_total < InpSMAPeriod) return 0;

   // Optimisation : ne calculer que les nouvelles bougies
   int limit = prev_calculated - 1;
   if(limit < 2) limit = 2; // On a besoin d'au moins 2 bougies d'historique (i-1 et i-2)

   // Copier les valeurs des indicateurs internes vers nos tableaux
   if(CopyBuffer(h_sma, 0, 0, rates_total, buf_SMA) <= 0) return 0;
   if(CopyBuffer(h_rsi, 0, 0, rates_total, buf_RSI) <= 0) return 0;

   // Boucle d'analyse bougie par bougie
   for(int i = limit; i < rates_total; i++)
   {
      // Réinitialiser les flèches à 0 (vide) par défaut
      buf_Buy[i]  = 0.0;
      buf_Sell[i] = 0.0;

      //-------------------------------------------------------------
      // 1. SIGNAL D'ACHAT (Flèche Verte)
      // - Le prix croise la SMA21 du bas vers le haut
      // - Le RSI est inférieur à 30
      //-------------------------------------------------------------
      bool isCrossUp = (close[i-2] <= buf_SMA[i-2] && close[i-1] > buf_SMA[i-1]);
      bool isRsiOversold = (buf_RSI[i-1] < InpRSILow);

      if(isCrossUp && isRsiOversold)
      {
         // Placer la flèche verte légèrement en dessous du plus bas de la bougie actuelle
         buf_Buy[i] = low[i] - (10 * _Point);
      }

      //-------------------------------------------------------------
      // 2. SIGNAL DE VENTE (Flèche Rouge)
      // - Le prix croise la SMA21 du haut vers le bas
      // - Le RSI est supérieur à 70
      //-------------------------------------------------------------
      bool isCrossDown = (close[i-2] >= buf_SMA[i-2] && close[i-1] < buf_SMA[i-1]);
      bool isRsiOverbought = (buf_RSI[i-1] > InpRSIHigh);

      if(isCrossDown && isRsiOverbought)
      {
         // Placer la flèche rouge légèrement au-dessus du plus haut de la bougie actuelle
         buf_Sell[i] = high[i] + (10 * _Point);
      }
   }

   return(rates_total);
}