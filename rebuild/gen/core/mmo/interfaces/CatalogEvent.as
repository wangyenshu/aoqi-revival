// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces
{
   import flash.events.Event;
   
   public class CatalogEvent extends Event
   {
      
      public static const onBuy:* = "onBuy";
      
      public static const onDiscount:* = "onDiscount";
      
      public var params:Object;
      
      public function CatalogEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
      
      override public function clone() : Event
      {
         return new CatalogEvent(this.type,this.params);
      }
      
      override public function toString() : String
      {
         return formatToString("CatalogEvent","type","bubbles","cancelable","eventPhase","params");
      }
   }
}

