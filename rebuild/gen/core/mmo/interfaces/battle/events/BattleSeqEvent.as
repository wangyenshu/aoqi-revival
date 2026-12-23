// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.events
{
   import flash.events.Event;
   
   public class BattleSeqEvent extends Event
   {
      
      public static const ON_BATTLE_NODE_START:String = "on_battle_node_start";
      
      public static const ON_BATTLE_NODE_END:String = "on_battle_node_end";
      
      private var _params:Object;
      
      public function BattleSeqEvent(param1:String, param2:Object = null)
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

