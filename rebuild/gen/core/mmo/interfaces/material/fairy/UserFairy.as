// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy
{
   import mmo.interfaces.material.fairy.level.FairyLevel;
   import mmo.interfaces.material.fairy.level.FairyMainSkillLevel;
   import mmo.interfaces.material.fairy.skill.FairyLeaderSkill;
   import mmo.interfaces.material.fairy.skill.FairyMainSkill;
   
   public class UserFairy
   {
      
      private var _userFairyId:Number;
      
      private var _fairyId:int;
      
      private var _currExp:int;
      
      private var _mainSkillLevel:int;
      
      public function UserFairy()
      {
         super();
      }
      
      public static function parse(param1:Object) : UserFairy
      {
         var _loc2_:UserFairy = new UserFairy();
         _loc2_.parseData(param1);
         return _loc2_;
      }
      
      public function parseData(param1:Object) : void
      {
         this._userFairyId = param1.ufid;
         this._fairyId = param1.fid;
         this._currExp = param1.exp;
         this._mainSkillLevel = param1.mslv;
      }
      
      public function get userFairyId() : Number
      {
         return this._userFairyId;
      }
      
      public function get fairyId() : int
      {
         return this._fairyId;
      }
      
      public function get fairyType() : int
      {
         return this.fairy.type;
      }
      
      public function get fairy() : Fairy
      {
         return Fairys.getFairyById(this._fairyId);
      }
      
      public function get currExp() : int
      {
         return this._currExp;
      }
      
      public function set currExp(param1:int) : void
      {
         this._currExp = param1;
      }
      
      public function get fairyLevel() : FairyLevel
      {
         return Fairys.getFairyLevelFromExp(this._fairyId,this._currExp);
      }
      
      public function get currLevel() : int
      {
         return this.fairyLevel.level;
      }
      
      public function get starLevel() : int
      {
         return this.fairy.starLevel;
      }
      
      public function get mainSkillLevel() : FairyMainSkillLevel
      {
         return Fairys.getFairyMainSkillByLevel(this.fairy.mainSkillId,this._mainSkillLevel);
      }
      
      public function get maxMainSkillLevel() : FairyMainSkillLevel
      {
         return Fairys.getFairyMainSkillMaxLevel(this.fairy.mainSkillId);
      }
      
      public function get mainSkillIsMax() : Boolean
      {
         var _loc1_:FairyMainSkillLevel = Fairys.getFairyMainSkillMaxLevel(this.fairy.mainSkillId);
         if(_loc1_ == null)
         {
            return true;
         }
         if(_loc1_.level == this._mainSkillLevel)
         {
            return true;
         }
         return false;
      }
      
      public function get mainSkill() : FairyMainSkill
      {
         return this.fairy.mainSkill;
      }
      
      public function get leaderSkill() : FairyLeaderSkill
      {
         return this.fairy.leaderSkill;
      }
      
      public function get heroPower() : int
      {
         var _loc1_:FairyLevel = this.fairyLevel;
         var _loc2_:FairyLeaderSkill = this.leaderSkill;
         return int(_loc1_.attack * 2 + _loc1_.recover * 2.5 + _loc1_.hp * 1 + this.mainSkill.fightRate);
      }
      
      public function getHeroPowerWithLeaderSkill(param1:String, param2:FairyLeaderSkill) : int
      {
         var _loc3_:FairyLevel = this.fairyLevel;
         var _loc4_:int = 0;
         if(FairysType.TypeNames.hasOwnProperty(param1) && FairysType.TypeNames[param1] == this.fairy.type)
         {
            return int((_loc3_.attack + param2.fixAtk) * 2 * param2.atkRate + (_loc3_.recover + param2.fixRecover) * 2.5 * param2.recoverRate + (_loc3_.hp + param2.fixHp) * 1 * param2.hpRate + this.mainSkill.fightRate);
         }
         if(FairysUseType.TypeNames.hasOwnProperty(param1) && FairysUseType.TypeNames[param1] == this.fairy.useType)
         {
            return int((_loc3_.attack + param2.fixAtk) * 2 * param2.atkRate + (_loc3_.recover + param2.fixRecover) * 2.5 * param2.recoverRate + (_loc3_.hp + param2.fixHp) * 1 * param2.hpRate + this.mainSkill.fightRate);
         }
         return int(_loc3_.attack * 2 + _loc3_.recover * 2.5 + _loc3_.hp * 1 + this.mainSkill.fightRate);
      }
      
      public function get isFullLevel() : Boolean
      {
         if(this.currLevel == this.fairy.maxLevel)
         {
            return true;
         }
         return false;
      }
   }
}

