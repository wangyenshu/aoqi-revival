// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.fight
{
   import flash.events.Event;
   
   public class PetFightEvent extends Event
   {
      
      public static const FIGHT_END:String = "fightEnd";
      
      public static const FIGHT_START:String = "fightStart";
      
      public static const ENTER_FIGHT_FAIL:String = "ENTER_FIGHT_FAIL";
      
      public static const SHOW_END_PANEL:String = "SHOW_END_PANEL";
      
      public static const ATTACK_DONE:String = "attackDone";
      
      public static const HURT_DONE:String = "hurtDone";
      
      public static const START_ATT:String = "startAtt";
      
      public static const NEXT_TURN:String = "nextTurn";
      
      public static const START_EFFECT:String = "startEffect";
      
      public static const GOT_PET:String = "gotPet";
      
      public static const START_AUTO_FIGHT:String = "startAutoFight";
      
      public static const END_AUTO_FIGHT:String = "endAutoFight";
      
      public static const CLICK_RESULT_PANEL:String = "CLICK_RESULT_PANEL";
      
      public static const CLICK_SKILL:* = "clickSkill";
      
      private var _params:Object;
      
      private var _isWin:Boolean;
      
      private var _raceId:int;
      
      private var _id:int;
      
      private var _isEscape:Boolean;
      
      private var _isCatchLevelUp:Boolean;
      
      private var _isCatched:Boolean;
      
      private var _isVsEscape:Boolean;
      
      public function PetFightEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get isWin() : Boolean
      {
         if(this._params != null && this._params.isWin != undefined)
         {
            this._isWin = this._params.isWin;
         }
         return this._isWin;
      }
      
      public function get raceId() : int
      {
         if(this._params != null && this._params.raceId != undefined)
         {
            this._raceId = this._params.raceId;
         }
         return this._raceId;
      }
      
      public function get id() : int
      {
         if(this._params != null && this._params.id != undefined)
         {
            this._id = this._params.id;
         }
         return this._id;
      }
      
      public function get isEscape() : Boolean
      {
         if(this._params != null && this._params.isEscape != undefined)
         {
            this._isEscape = this._params.isEscape;
         }
         return this._isEscape;
      }
      
      public function get isCatchLevelUp() : Boolean
      {
         if(this._params != null && this._params.isCatchLevelUp != undefined)
         {
            this._isCatchLevelUp = this._params.isCatchLevelUp;
         }
         return this._isCatchLevelUp;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      public function get isCatched() : Boolean
      {
         if(this._params != null && this._params.isCatched != undefined)
         {
            this._isCatched = this._params.isCatched;
         }
         return this._isCatched;
      }
      
      public function get isVsEscape() : Boolean
      {
         if(this._params != null && this._params.isVsEscape != undefined)
         {
            this._isVsEscape = this._params.isVsEscape;
         }
         return this._isVsEscape;
      }
   }
}

