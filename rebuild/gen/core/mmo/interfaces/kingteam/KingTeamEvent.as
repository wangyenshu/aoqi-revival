// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.kingteam
{
   import flash.events.Event;
   
   public class KingTeamEvent extends Event
   {
      
      public static const JOIN_TEAM:String = "JOIN_TEAM";
      
      public static const CLOSE_ALL_PANEL:String = "CLOSE_ALL_PANEL";
      
      private var _params:Object;
      
      public function KingTeamEvent(param1:String, param2:Object = null)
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

