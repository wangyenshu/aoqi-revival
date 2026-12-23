// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.catalog
{
   import flash.events.Event;
   
   public class LoadBookEvent extends Event
   {
      
      public static const ON_LOADED:String = "LoadBookEvnet_ON_LOADED";
      
      public static const ON_CLOSE:String = "LoadBookEvent_ON_CLOSE";
      
      public static const ON_READING_WEEKLY:String = "onReadingWeekly";
      
      public static const TRY_CLOSE:String = "LoadBookEvent_TRY_CLOSE";
      
      public var params:Object;
      
      public function LoadBookEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
      
      override public function clone() : Event
      {
         return new LoadBookEvent(this.type,this.params);
      }
   }
}

