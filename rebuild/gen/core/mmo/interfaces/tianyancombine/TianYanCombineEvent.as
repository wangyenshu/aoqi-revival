// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.tianyancombine
{
   import flash.events.Event;
   
   public class TianYanCombineEvent extends Event
   {
      
      public static const ON_REMAIN_COUNT_CHANGE:String = "on_remain_count_change";
      
      private var _params:*;
      
      public function TianYanCombineEvent(param1:String, param2:*, param3:Boolean = false, param4:Boolean = false)
      {
         this._params = param2;
         super(param1,param3,param4);
      }
      
      public function get params() : *
      {
         return this._params;
      }
   }
}

