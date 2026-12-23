// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.events
{
   import flash.events.Event;
   
   public class BattleSyncEvent extends Event
   {
      
      public static const PLAYER_SHIFT:String = "BattleSyncEvent_PlayerShift";
      
      public static const PLAYER_DELETE:String = "BattleSyncEvent_PlayerDelete";
      
      private var _params:Object;
      
      public function BattleSyncEvent(param1:String, param2:Object = null)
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

