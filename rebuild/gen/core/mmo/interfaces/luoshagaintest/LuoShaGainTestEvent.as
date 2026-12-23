// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.luoshagaintest
{
   import flash.events.Event;
   
   public class LuoShaGainTestEvent extends Event
   {
      
      public static const INFO_UPDATE:String = "luosha_gain_test_info_update";
      
      public static const SUMMON_SUCC:String = "luosha_gain_test_summon_succ";
      
      private var _params:Object;
      
      public function LuoShaGainTestEvent(param1:String, param2:Object = null)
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

