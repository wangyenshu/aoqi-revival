// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.exchange
{
   public class ExchangeCenterOffer
   {
      
      public var targetType:int;
      
      public var targetId:int;
      
      public var pageId:int;
      
      public var subTabId:int;
      
      public var bonusId:int;
      
      public var bonusNum:int;
      
      public var costType:int;
      
      public var costId:int;
      
      public var costNum:int;
      
      public var maxExchangeTimes:int;
      
      public var affordableTimes:int;
      
      public var limits:Array;
      
      public var priceText:String;
      
      public var jumpKey:String;
      
      public function ExchangeCenterOffer()
      {
         super();
         this.limits = [];
         this.priceText = "";
      }
      
      public function get costKey() : String
      {
         return this.costType + ":" + this.costId;
      }
   }
}

