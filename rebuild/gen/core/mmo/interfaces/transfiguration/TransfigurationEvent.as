// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.transfiguration
{
   import flash.events.Event;
   
   public class TransfigurationEvent extends Event
   {
      
      public static const OnClothesWeared:String = "OnClothesWeared";
      
      public var params:Object;
      
      public function TransfigurationEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

