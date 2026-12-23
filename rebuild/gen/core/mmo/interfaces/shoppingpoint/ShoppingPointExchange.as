// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoppingpoint
{
   import mmo.region.Translator;
   
   public class ShoppingPointExchange
   {
      
      public var id:int;
      
      public var name:String;
      
      public var type:int;
      
      public var mid:int;
      
      public var point:int;
      
      public var exchangeId:int;
      
      public var maxQuantity:int;
      
      public var isOnline:Boolean;
      
      public var exchangeList:Array;
      
      public function ShoppingPointExchange(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:int, param8:Boolean, param9:Array = null)
      {
         super();
         this.id = param1;
         this.name = Translator.translate(param2);
         this.type = param3;
         this.mid = param4;
         this.point = param5;
         this.exchangeId = param6;
         this.maxQuantity = param7;
         this.isOnline = param8;
         this.exchangeList = param9;
      }
   }
}

