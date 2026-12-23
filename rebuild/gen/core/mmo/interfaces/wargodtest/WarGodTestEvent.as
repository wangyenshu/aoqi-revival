// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.wargodtest
{
   import flash.events.Event;
   
   public class WarGodTestEvent extends Event
   {
      
      public static const INFO_UPDATE:String = "war_god_test_info_update";
      
      public static const SUMMON_SUCC:String = "war_god_test_summon_succ";
      
      private var _params:Object;
      
      public function WarGodTestEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

