// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.events
{
   import flash.events.Event;
   
   public class BattlePetDragonEvent extends Event
   {
      
      public static const PET_DRAGON_ATTACK_START:String = "PET_DRAGON_ATTACK_START";
      
      public static const PET_DRAGON_ATTACK_FINISHED:String = "PET_DRAGON_ATTACK_FINISHED";
      
      private var _params:Object;
      
      public function BattlePetDragonEvent(param1:String, param2:Object = null)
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

