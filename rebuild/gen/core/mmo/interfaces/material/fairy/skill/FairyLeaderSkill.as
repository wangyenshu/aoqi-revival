// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.skill
{
   public class FairyLeaderSkill
   {
      
      private var _skillId:int;
      
      private var _name:String;
      
      private var _desc:String;
      
      private var _extData:Object;
      
      private var _recoverRate:Number;
      
      private var _hpRate:Number;
      
      private var _atkRate:Number;
      
      private var _fixAtk:int;
      
      private var _fixRecover:int;
      
      private var _fixHp:int;
      
      private var _otherFix:int;
      
      private var _fightPowerLimit:String;
      
      public function FairyLeaderSkill(param1:int, param2:String, param3:String, param4:Number, param5:Number, param6:Number, param7:int, param8:int, param9:int, param10:int, param11:String, param12:Object = null)
      {
         super();
         this._skillId = param1;
         this._desc = param3;
         this._name = param2;
         this._extData = param12;
         this._recoverRate = param5;
         this._hpRate = param6;
         this._atkRate = param4;
         this._fixAtk = param7;
         this._fixRecover = param8;
         this._fixHp = param9;
         this._otherFix = param10;
         this._fightPowerLimit = param11;
      }
      
      public function get fightPowerLimit() : String
      {
         return this._fightPowerLimit;
      }
      
      public function get recoverRate() : Number
      {
         return this._recoverRate;
      }
      
      public function get hpRate() : Number
      {
         return this._hpRate;
      }
      
      public function get atkRate() : Number
      {
         return this._atkRate;
      }
      
      public function get fixAtk() : int
      {
         return this._fixAtk;
      }
      
      public function get fixRecover() : int
      {
         return this._fixRecover;
      }
      
      public function get fixHp() : int
      {
         return this._fixHp;
      }
      
      public function get otherFix() : int
      {
         return this._otherFix;
      }
      
      public function get skillId() : int
      {
         return this._skillId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get extData() : Object
      {
         return this._extData;
      }
   }
}

