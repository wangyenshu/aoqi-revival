// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fb
{
   import flash.events.Event;
   
   public class FbEvent extends Event
   {
      
      public static const ENTER_FB:String = "EnterFb";
      
      public static const LEAVE_FB:String = "LeaveFb";
      
      public static const ON_TRYGET_CASE:String = "onTryGetCase";
      
      public static const ON_FIN_FB:String = "onGainBonus";
      
      public static const BATTLE_LOSE:String = "BattleLose";
      
      public static const ON_GET_SCENE_PET_INFO:String = "onGetScenePetInfo";
      
      public static const ON_KILL_ALL_MONSTER:String = "onKillAllMonster";
      
      public static const ON_GET_BEST_PRAISE:String = "onGetbestPraise";
      
      public static const ON_HEAL_HP_AND_PP:String = "onHealHpAndPP";
      
      private var _param:Object;
      
      public function FbEvent(param1:String, param2:Object)
      {
         super(param1,false,false);
         this._param = param2;
      }
      
      public function get param() : Object
      {
         return this._param;
      }
   }
}

