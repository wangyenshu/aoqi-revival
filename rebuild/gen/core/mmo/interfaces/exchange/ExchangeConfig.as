// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.exchange
{
   public class ExchangeConfig
   {
      
      private var _exchangeNeedItemIds:Array = [413,414];
      
      private var _exchangeFormulaIds:Array = [270,271,272,273,274];
      
      private var _exchangeNeedItemIndexs:Array = [0,0,0,0,1];
      
      private var _exchangeItemNeeds:Array = [2,2,3,5,10];
      
      private var _exchangeTimeCounts:Array = [2,2,2,2,-1];
      
      private var _exchangeUpperLimitTips:Array = [];
      
      public var _exchangeItemNoEnoughTips:Array = [];
      
      private var _exConfirmCallbacks:Array = [];
      
      private var _exchangeCallbacks:Array = [];
      
      private var _clothesExchangeNeedItemId:int = 413;
      
      private var _clothesExchangeConfig:Object = {};
      
      public function ExchangeConfig()
      {
         super();
      }
      
      public function get exchangeNeedItemIds() : Array
      {
         return this._exchangeNeedItemIds;
      }
      
      public function set exchangeNeedItemIds(param1:Array) : void
      {
         this._exchangeNeedItemIds = param1;
      }
      
      public function get exchangeFormulaIds() : Array
      {
         return this._exchangeFormulaIds;
      }
      
      public function set exchangeFormulaIds(param1:Array) : void
      {
         this._exchangeFormulaIds = param1;
      }
      
      public function get exchangeNeedItemIndexs() : Array
      {
         return this._exchangeNeedItemIndexs;
      }
      
      public function set exchangeNeedItemIndexs(param1:Array) : void
      {
         this._exchangeNeedItemIndexs = param1;
      }
      
      public function get exchangeItemNeeds() : Array
      {
         return this._exchangeItemNeeds;
      }
      
      public function set exchangeItemNeeds(param1:Array) : void
      {
         this._exchangeItemNeeds = param1;
      }
      
      public function get exchangeTimeCounts() : Array
      {
         return this._exchangeTimeCounts;
      }
      
      public function set exchangeTimeCounts(param1:Array) : void
      {
         this._exchangeTimeCounts = param1;
      }
      
      public function get exchangeUpperLimitTips() : Array
      {
         return this._exchangeUpperLimitTips;
      }
      
      public function set exchangeUpperLimitTips(param1:Array) : void
      {
         this._exchangeUpperLimitTips = param1;
      }
      
      public function get exchangeItemNoEnoughTips() : Array
      {
         return this._exchangeItemNoEnoughTips;
      }
      
      public function set exchangeItemNoEnoughTips(param1:Array) : void
      {
         this._exchangeItemNoEnoughTips = param1;
      }
      
      public function get exConfirmCallbacks() : Array
      {
         return this._exConfirmCallbacks;
      }
      
      public function set exConfirmCallbacks(param1:Array) : void
      {
         this._exConfirmCallbacks = param1;
      }
      
      public function get exchangeCallbacks() : Array
      {
         return this._exchangeCallbacks;
      }
      
      public function set exchangeCallbacks(param1:Array) : void
      {
         this._exchangeCallbacks = param1;
      }
      
      public function get clothesExchangeNeedItemId() : int
      {
         return this._clothesExchangeNeedItemId;
      }
      
      public function set clothesExchangeNeedItemId(param1:int) : void
      {
         this._clothesExchangeNeedItemId = param1;
      }
      
      public function get clothesExchangeConfig() : Object
      {
         return this._clothesExchangeConfig;
      }
      
      public function set clothesExchangeConfig(param1:Object) : void
      {
         this._clothesExchangeConfig = param1;
      }
   }
}

