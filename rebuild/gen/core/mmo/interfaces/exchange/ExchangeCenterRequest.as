// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.exchange
{
   public class ExchangeCenterRequest
   {
      
      public static const ACTION_QUERY:String = "itemPushQuery";
      
      public static const ACTION_EXCHANGE:String = "itemPushExchange";
      
      public static const ACTION_ACQUIRE_COST:String = "itemPushAcquireCost";
      
      public var action:String;
      
      public var type:int;
      
      public var id:int;
      
      public var gapCount:int;
      
      public var offer:ExchangeCenterOffer;
      
      public var callback:Function;
      
      public function ExchangeCenterRequest(param1:String)
      {
         super();
         this.action = param1;
      }
      
      public static function query(param1:int, param2:int, param3:int, param4:Function) : ExchangeCenterRequest
      {
         var _loc5_:ExchangeCenterRequest = new ExchangeCenterRequest(ACTION_QUERY);
         _loc5_.type = param1;
         _loc5_.id = param2;
         _loc5_.gapCount = param3;
         _loc5_.callback = param4;
         return _loc5_;
      }
      
      public static function exchange(param1:ExchangeCenterOffer, param2:int, param3:Function) : ExchangeCenterRequest
      {
         var _loc4_:ExchangeCenterRequest = new ExchangeCenterRequest(ACTION_EXCHANGE);
         _loc4_.offer = param1;
         _loc4_.gapCount = param2;
         _loc4_.callback = param3;
         return _loc4_;
      }
      
      public static function acquireCost(param1:ExchangeCenterOffer, param2:Function) : ExchangeCenterRequest
      {
         var _loc3_:ExchangeCenterRequest = new ExchangeCenterRequest(ACTION_ACQUIRE_COST);
         _loc3_.offer = param1;
         _loc3_.callback = param2;
         return _loc3_;
      }
   }
}

