// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fairy
{
   import flash.events.Event;
   
   public class FairyServiceEvent extends Event
   {
      
      public static const FairyFightSpaceEnd:String = "FairyFightSpaceEnd";
      
      public static const FairyBattleEnd:String = "FairyNormalBattleEnd";
      
      private var _params:Object;
      
      public function FairyServiceEvent(param1:String, param2:Object = null, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

