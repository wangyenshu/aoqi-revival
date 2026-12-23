// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.fairy.buff.FairyFriendBuff;
   import mmo.interfaces.material.fairy.level.FairyLevel;
   import mmo.interfaces.material.fairy.level.FairyLevelExpTypes;
   import mmo.interfaces.material.fairy.level.FairyMainSkillLevel;
   import mmo.interfaces.material.fairy.skill.FairyLeaderSkill;
   import mmo.interfaces.material.fairy.skill.FairyMainSkill;
   
   public class Fairys
   {
      
      private static var _mainSkillData:Object;
      
      private static var _mainSkillLvlData:Object;
      
      private static var _fairyNameToIdMap:Object;
      
      private static const FairysConfig:Class = ApplicationDomain.currentDomain.getDefinition("mmo.fairyconfig.FairysData") as Class;
      
      private static const FairyLeaderSkillsConfig:Class = ApplicationDomain.currentDomain.getDefinition("mmo.fairyconfig.FairyLeaderSkillsData") as Class;
      
      private static const FairyMainSkillsConfig:Class = ApplicationDomain.currentDomain.getDefinition("mmo.fairyconfig.FairyMainSkillsData") as Class;
      
      private static const FairyFriendBuffConfig:Class = ApplicationDomain.currentDomain.getDefinition("mmo.fairyconfig.FairyFriendBuffData") as Class;
      
      private static var _xml_main_skill:XML = FairyMainSkillsConfig["xml_skill"];
      
      public function Fairys()
      {
         super();
      }
      
      public static function getFairys() : Array
      {
         var _loc3_:String = null;
         var _loc1_:Object = FairysConfig["data"];
         var _loc2_:Array = [];
         for(_loc3_ in _loc1_)
         {
            _loc2_.push(_loc1_[_loc3_]);
         }
         return _loc2_;
      }
      
      public static function getFairyById(param1:int) : Fairy
      {
         var _loc2_:Object = FairysConfig["data"];
         if(!_loc2_.hasOwnProperty(param1))
         {
            throw new Error("没有此精灵：" + param1);
         }
         return _loc2_[param1];
      }
      
      public static function getFairyLevelFromExp(param1:int, param2:int) : FairyLevel
      {
         var _loc3_:Fairy = getFairyById(param1);
         if(_loc3_ == null)
         {
            throw new Error("没有这只精灵啊！");
         }
         var _loc4_:int = FairyLevelExpTypes.getLevelByExpType(_loc3_.expUpType,param2);
         return getFairyLevel(param1,_loc4_);
      }
      
      public static function getFairyLevel(param1:int, param2:int) : FairyLevel
      {
         var _loc3_:Fairy = getFairyById(param1);
         if(_loc3_ == null)
         {
            throw new Error("没有这只精灵啊！");
         }
         var _loc4_:int = _loc3_.baseRecover + (param2 - 1) * _loc3_.recoverRate;
         var _loc5_:int = _loc3_.baseHp + (param2 - 1) * _loc3_.hpUpRate;
         var _loc6_:int = _loc3_.baseAttack + (param2 - 1) * _loc3_.atkUpRate;
         var _loc7_:int = FairyLevelExpTypes.getNeedExpByType(_loc3_.expUpType,param2);
         return new FairyLevel(param1,param2,_loc6_,_loc4_,_loc5_,_loc7_);
      }
      
      public static function getFairyLeaderSkillById(param1:int) : FairyLeaderSkill
      {
         var _loc2_:Object = FairyLeaderSkillsConfig["data"];
         if(!_loc2_.hasOwnProperty(param1))
         {
            throw new Error("精灵没有此队长技能：" + param1);
         }
         return _loc2_[param1];
      }
      
      public static function getFairyMainSkillMaxLevel(param1:int) : FairyMainSkillLevel
      {
         var _loc2_:int = 1;
         while(getFairyMainSkillByLevel(param1,_loc2_) != null)
         {
            _loc2_++;
         }
         _loc2_--;
         return getFairyMainSkillByLevel(param1,_loc2_);
      }
      
      public static function getFairyIdByName(param1:String) : int
      {
         var _loc2_:Array = null;
         var _loc3_:Fairy = null;
         if(!_fairyNameToIdMap)
         {
            _fairyNameToIdMap = {};
            _loc2_ = getFairys();
            for each(_loc3_ in _loc2_)
            {
               _fairyNameToIdMap[_loc3_.name] = _loc3_.fairyId;
            }
         }
         if(!_fairyNameToIdMap.hasOwnProperty(param1))
         {
            throw new Error("无法索引id的精灵名字：" + param1);
         }
         return _fairyNameToIdMap[param1];
      }
      
      public static function getLeaderBuffClassName(param1:int) : String
      {
         var _loc2_:Object = FairyLeaderSkillsConfig["leaderBuffClassMap"];
         if(!_loc2_.hasOwnProperty(param1))
         {
            throw new Error("无法找到队长buff类" + param1);
         }
         return String(_loc2_[param1]);
      }
      
      public static function getFairyMainSkillById(param1:int) : FairyMainSkill
      {
         if(_mainSkillData == null)
         {
            parseMainSkillData();
         }
         var _loc2_:Object = _mainSkillData;
         if(!_loc2_.hasOwnProperty(param1))
         {
            throw new Error("精灵没有此主技能：" + param1);
         }
         return _loc2_[param1];
      }
      
      public static function getFairyMainSkillByLevel(param1:int, param2:int) : FairyMainSkillLevel
      {
         if(_mainSkillLvlData == null)
         {
            parseMainSkillData();
         }
         var _loc3_:String = param1.toString() + "_" + param2.toString();
         var _loc4_:Object = _mainSkillLvlData;
         return _loc4_[_loc3_];
      }
      
      public static function getFairyMainSkillDescByLevel(param1:int, param2:int) : String
      {
         if(_mainSkillLvlData == null)
         {
            parseMainSkillData();
         }
         var _loc3_:String = param1.toString() + "_" + param2.toString();
         var _loc4_:Object = _mainSkillLvlData;
         var _loc5_:FairyMainSkillLevel = _loc4_[_loc3_];
         if(_loc5_ == null)
         {
            throw new Error("技能等级不对！" + param1 + "," + param2);
         }
         return _loc5_.desc;
      }
      
      public static function getFairyFriendBuffById(param1:int) : FairyFriendBuff
      {
         var _loc2_:Object = FairyFriendBuffConfig["data"];
         if(!_loc2_.hasOwnProperty(param1))
         {
            throw new Error("没有此buff" + param1);
         }
         return _loc2_[param1];
      }
      
      private static function parseMainSkillData() : void
      {
         var _loc2_:XML = null;
         var _loc3_:int = 0;
         var _loc4_:FairyMainSkill = null;
         var _loc5_:XML = null;
         var _loc6_:String = null;
         _mainSkillData = {};
         _mainSkillLvlData = {};
         var _loc1_:XMLList = _xml_main_skill.skill.mianSkill;
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = int(_loc2_.@skillId);
            _loc4_ = new FairyMainSkill(_loc3_,_loc2_.@skillName,_loc2_.@skillMaxLevel,_loc2_.@fightRate);
            _mainSkillData[_loc3_.toString()] = _loc4_;
            for each(_loc5_ in _loc2_.skillLevel)
            {
               _loc6_ = _loc3_.toString() + "_" + _loc5_.@skillLvl;
               _mainSkillLvlData[_loc6_] = new FairyMainSkillLevel(_loc3_,_loc5_.@skillLvl,_loc5_.@skillDec,_loc5_.@initRound,_loc5_.@normalRound,_loc5_.@buffIds);
            }
         }
      }
   }
}

