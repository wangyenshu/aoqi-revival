// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.battle
{
   import mmo.loader.common.datastructures.HashMap;
   
   public class ComputableBattleProperty
   {
      
      private static const PET_ORIGINAL_VIGOUR:int = 50;
      
      private var _maxHP:Number;
      
      private var _physicalAttack:Number;
      
      private var _physicalDefence:Number;
      
      private var _magicAttack:Number;
      
      private var _magicDefence:Number;
      
      private var _ultimateAttack:Number;
      
      private var _ultimateDefence:Number;
      
      private var _hitRate:Number;
      
      private var _evasionRate:Number;
      
      private var _strikeRate:Number;
      
      private var _blockRate:Number;
      
      private var _criticalRate:Number;
      
      private var _antiCriticalRate:Number;
      
      private var _criticalDamageRate:Number;
      
      private var _originalVigour:int;
      
      private var _minVigour:int;
      
      private var _speed:int;
      
      private var _superPhysicalAttack:Number;
      
      private var _superPhysicalDefence:Number;
      
      private var _superMagicAttack:Number;
      
      private var _superMagicDefence:Number;
      
      private var _raceTypeId_Addition:Object;
      
      private var _raceTypeId_Resistance:Object;
      
      private var _calProperty:CalProperty;
      
      private var _values:HashMap = new HashMap();
      
      public function ComputableBattleProperty()
      {
         super();
      }
      
      private static function fixRate(param1:Number) : Number
      {
         return Math.round(param1 * 100) / 100;
      }
      
      private static function modify(param1:Number) : Number
      {
         return Math.floor(param1);
      }
      
      public function get maxHP() : Number
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_MAX_HP));
      }
      
      public function get physicalAttack() : Number
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_PHYSICAL_ATTACK));
      }
      
      public function get physicalDefence() : Number
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_PHYSICAL_DEFENCE));
      }
      
      public function get magicAttack() : Number
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_MAGIC_ATTACK));
      }
      
      public function get magicDefence() : Number
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_MAGIC_DEFENCE));
      }
      
      public function get ultimateAttack() : Number
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_ULTIMATE_ATTACK));
      }
      
      public function get ultimateDefence() : Number
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_ULTIMATE_DEFENCE));
      }
      
      public function get hitRate() : Number
      {
         return fixRate(this.findValue(PetBattlePropertyType.EXT_HIT_RATE));
      }
      
      public function get evasionRate() : Number
      {
         return fixRate(this.findValue(PetBattlePropertyType.EXT_EVASION_RATE));
      }
      
      public function get strikeRate() : Number
      {
         return fixRate(this.findValue(PetBattlePropertyType.EXT_STRIKE_RATE));
      }
      
      public function get blockRate() : Number
      {
         return fixRate(this.findValue(PetBattlePropertyType.EXT_BLOCK_RATE));
      }
      
      public function get criticalRate() : Number
      {
         return fixRate(this.findValue(PetBattlePropertyType.EXT_CRITICAL_RATE));
      }
      
      public function get antiCriticalRate() : Number
      {
         return fixRate(this.findValue(PetBattlePropertyType.EXT_ANTI_CRITICAL_RATE));
      }
      
      public function get criticalDamageRate() : Number
      {
         return this.findValue(PetBattlePropertyType.EXT_CRITICAL_DAMAGE_RATE);
      }
      
      public function get vigour() : int
      {
         return this.findValue(PetBattlePropertyType.EXT_ORIGINAL_VIGOUR) + PET_ORIGINAL_VIGOUR;
      }
      
      public function get minVigour() : int
      {
         return this.findValue(PetBattlePropertyType.EXT_MIN_VIGOUR);
      }
      
      public function get speed() : int
      {
         return this.findValue(PetBattlePropertyType.EXT_SPEED);
      }
      
      public function get superPhysicalAttack() : int
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_SUPER_PHYSICAL_ATTACK));
      }
      
      public function get superPhysicalDefence() : int
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_SUPER_PHYSICAL_DEFENCE));
      }
      
      public function get superMagicAttack() : int
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_SUPER_MAGIC_ATTACK));
      }
      
      public function get superMagicDefence() : int
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_SUPER_MAGIC_DEFENCE));
      }
      
      public function get raceTypeId_Addition() : Object
      {
         return this._raceTypeId_Addition;
      }
      
      public function get raceTypeId_Resistance() : Object
      {
         return this._raceTypeId_Resistance;
      }
      
      public function get strengthenPower() : int
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_STRENGTHEN_POWER));
      }
      
      public function get resistPower() : int
      {
         return modify(this.findValue(PetBattlePropertyType.EXT_RESIST_POWER));
      }
      
      private function findValue(param1:PetBattlePropertyType) : Number
      {
         if(!this._values.containsKey(param1.id))
         {
            this._values.add(param1.id,this._calProperty.getValue(param1));
         }
         return this._values.getValue(param1.id);
      }
      
      public function reset(param1:Array, param2:int, param3:Number) : void
      {
         this._calProperty = new CalProperty(param1,param2,param3);
         this._values.clear();
      }
      
      public function getPropertyValueByOrderKey(param1:int) : Number
      {
         switch(param1)
         {
            case 0:
               return this.maxHP;
            case 1:
               return this.physicalAttack;
            case 2:
               return this.physicalDefence;
            case 3:
               return this.magicAttack;
            case 4:
               return this.magicDefence;
            case 5:
               return this.ultimateAttack;
            case 6:
               return this.ultimateDefence;
            case 7:
               return this.speed;
            case 8:
               return this.superPhysicalAttack;
            case 9:
               return this.superPhysicalDefence;
            case 10:
               return this.superMagicAttack;
            case 11:
               return this.superMagicDefence;
            default:
               return 0;
         }
      }
      
      public function getHidePropertyValueByOrderKey(param1:int) : Number
      {
         switch(param1)
         {
            case 0:
               return this.criticalRate;
            case 1:
               return this.antiCriticalRate;
            case 2:
               return this.hitRate;
            case 3:
               return this.evasionRate;
            case 4:
               return this.strikeRate;
            case 5:
               return this.blockRate;
            default:
               return 0;
         }
      }
   }
}

import mmo.interfaces.pet.battle.BattlePropertySource;
import mmo.interfaces.pet.battle.IBattlePropertySource;
import mmo.interfaces.pet.battle.PetBattlePropertyType;

class CalProperty
{
   
   private var level:int;
   
   private var pSource:BattlePropertySource;
   
   private var growRatio:Number;
   
   public function CalProperty(param1:Array, param2:int, param3:Number)
   {
      var _loc4_:IBattlePropertySource = null;
      super();
      this.level = param2;
      this.pSource = new BattlePropertySource();
      for each(_loc4_ in param1)
      {
         this.pSource.addUp(_loc4_);
      }
      this.growRatio = param3;
   }
   
   public function getValue(param1:PetBattlePropertyType) : Number
   {
      var _loc3_:Number = NaN;
      var _loc4_:Number = NaN;
      var _loc5_:Number = NaN;
      var _loc6_:Number = NaN;
      var _loc7_:Number = NaN;
      var _loc8_:Number = NaN;
      var _loc9_:Number = NaN;
      var _loc10_:Number = NaN;
      var _loc11_:Number = NaN;
      var _loc12_:Number = NaN;
      var _loc13_:Number = NaN;
      var _loc14_:Number = NaN;
      var _loc15_:Number = NaN;
      var _loc16_:Number = NaN;
      var _loc17_:Number = NaN;
      var _loc18_:Number = NaN;
      var _loc19_:Number = NaN;
      var _loc20_:Number = NaN;
      var _loc21_:Number = NaN;
      var _loc22_:Number = NaN;
      var _loc23_:Number = NaN;
      var _loc24_:Number = NaN;
      var _loc25_:Number = NaN;
      var _loc26_:Number = NaN;
      var _loc27_:Number = NaN;
      var _loc28_:Number = NaN;
      var _loc29_:Number = NaN;
      var _loc30_:Number = NaN;
      var _loc31_:Number = NaN;
      var _loc32_:Number = NaN;
      var _loc33_:Number = NaN;
      var _loc34_:Number = NaN;
      var _loc35_:Number = NaN;
      var _loc36_:Number = NaN;
      var _loc37_:Number = NaN;
      var _loc38_:Number = NaN;
      var _loc39_:Number = NaN;
      var _loc40_:Number = NaN;
      var _loc41_:Number = NaN;
      var _loc42_:Number = NaN;
      var _loc43_:Number = NaN;
      var _loc44_:Number = NaN;
      var _loc45_:Number = NaN;
      var _loc46_:Number = NaN;
      var _loc47_:Number = NaN;
      var _loc48_:Number = NaN;
      var _loc49_:Number = NaN;
      var _loc50_:Number = NaN;
      var _loc51_:Number = NaN;
      var _loc52_:Number = NaN;
      var _loc53_:Number = NaN;
      var _loc54_:Number = NaN;
      var _loc55_:Number = NaN;
      if(!param1.needCalculate)
      {
         return this.getValueDirectly(param1);
      }
      var _loc2_:Number = this.level * this.growRatio;
      if(param1 == PetBattlePropertyType.EXT_MAX_HP)
      {
         _loc3_ = Number(this.getValue(PetBattlePropertyType.RACE_MAX_HP));
         _loc4_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_MAX_HP));
         _loc5_ = 0.06 * _loc2_ * _loc3_ + 0.06 * 3 * _loc4_ * _loc2_ + 20 * _loc2_ + this.getValueDirectly(PetBattlePropertyType.EQUIPMENTS_MAX_HP) + this.getValueDirectly(PetBattlePropertyType.EXT_MAX_HP);
         _loc6_ = this.getValue(PetBattlePropertyType.PERCENT_MAX_HP) + 1;
         return _loc5_ * _loc6_;
      }
      if(param1 == PetBattlePropertyType.EXT_PHYSICAL_ATTACK)
      {
         _loc7_ = Number(this.getValue(PetBattlePropertyType.RACE_PHYSICAL_ATTACK));
         _loc8_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_PHYSICAL_ATTACK));
         _loc9_ = 0.04 * _loc7_ * _loc2_ + 0.04 * 3 * _loc8_ * _loc2_ + 20 * _loc2_ + this.getValueDirectly(PetBattlePropertyType.EXT_PHYSICAL_ATTACK);
         _loc10_ = this.getValue(PetBattlePropertyType.PERCENT_PHYSICAL_ATTACK) + 1;
         return _loc9_ * _loc10_;
      }
      if(param1 == PetBattlePropertyType.EXT_PHYSICAL_DEFENCE)
      {
         _loc11_ = Number(this.getValue(PetBattlePropertyType.RACE_PHYSICAL_DEFENCE));
         _loc12_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_PHYSICAL_DEFENCE));
         _loc13_ = 0.04 * _loc11_ * _loc2_ + 0.04 * 3 * _loc12_ * _loc2_ + this.getValueDirectly(PetBattlePropertyType.EXT_PHYSICAL_DEFENCE);
         _loc14_ = this.getValue(PetBattlePropertyType.PERCENT_PHYSICAL_DEFENCE) + 1;
         return _loc13_ * _loc14_;
      }
      if(param1 == PetBattlePropertyType.EXT_MAGIC_ATTACK)
      {
         _loc15_ = Number(this.getValue(PetBattlePropertyType.RACE_MAGIC_ATTACK));
         _loc16_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_MAGIC_ATTACK));
         _loc17_ = 0.05 * _loc15_ * _loc2_ + 0.05 * 3 * _loc16_ * _loc2_ + 20 * _loc2_ + this.getValueDirectly(PetBattlePropertyType.EXT_MAGIC_ATTACK);
         _loc18_ = this.getValue(PetBattlePropertyType.PERCENT_MAGIC_ATTACK) + 1;
         return _loc17_ * _loc18_;
      }
      if(param1 == PetBattlePropertyType.EXT_MAGIC_DEFENCE)
      {
         _loc19_ = Number(this.getValue(PetBattlePropertyType.RACE_MAGIC_DEFENCE));
         _loc20_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_MAGIC_DEFENCE));
         _loc21_ = 0.055 * _loc19_ * _loc2_ + 0.055 * 3 * _loc20_ * _loc2_ + this.getValueDirectly(PetBattlePropertyType.EXT_MAGIC_DEFENCE);
         _loc22_ = this.getValue(PetBattlePropertyType.PERCENT_MAGIC_DEFENCE) + 1;
         return _loc21_ * _loc22_;
      }
      if(param1 == PetBattlePropertyType.EXT_ULTIMATE_ATTACK)
      {
         _loc23_ = Number(this.getValue(PetBattlePropertyType.RACE_ULTIMATE_ATTACK));
         _loc24_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_ULTIMATE_ATTACK));
         _loc25_ = 0.12 * _loc23_ * _loc2_ + 0.12 * 3 * _loc24_ * _loc2_ + 30 * _loc2_ + this.getValueDirectly(PetBattlePropertyType.EXT_ULTIMATE_ATTACK);
         _loc26_ = this.getValue(PetBattlePropertyType.PERCENT_ULTIMATE_ATTACK) + 1;
         return _loc25_ * _loc26_;
      }
      if(param1 == PetBattlePropertyType.EXT_ULTIMATE_DEFENCE)
      {
         _loc27_ = Number(this.getValue(PetBattlePropertyType.RACE_ULTIMATE_DEFENCE));
         _loc28_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_ULTIMATE_DEFENCE));
         _loc29_ = 0.12 * _loc27_ * _loc2_ + 0.12 * 3 * _loc28_ * _loc2_ + this.getValueDirectly(PetBattlePropertyType.EXT_ULTIMATE_DEFENCE);
         _loc30_ = this.getValue(PetBattlePropertyType.PERCENT_ULTIMATE_DEFENCE) + 1;
         return _loc29_ * _loc30_;
      }
      if(param1 == PetBattlePropertyType.EXT_SPEED)
      {
         _loc31_ = Number(this.getValue(PetBattlePropertyType.RACE_SPEED));
         _loc32_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_SPEED));
         _loc33_ = (0.06 * _loc31_ * _loc2_ + 0.06 * 3 * _loc32_ * _loc2_ + 20 * _loc2_ + this.getValueDirectly(PetBattlePropertyType.EXT_SPEED)) / 20 + this.getValueDirectly(PetBattlePropertyType.EQUIPMENTS_SPEED);
         _loc34_ = this.getValue(PetBattlePropertyType.PERCENT_SPEED) + 1;
         _loc35_ = this.getValue(PetBattlePropertyType.EQUIPMENTS_SPEED_RATE) + 1;
         return _loc33_ * _loc34_ * _loc35_;
      }
      if(param1 == PetBattlePropertyType.EXT_SUPER_PHYSICAL_ATTACK)
      {
         _loc36_ = Number(this.getValue(PetBattlePropertyType.RACE_SUPER_PHYSICAL_ATTACK));
         _loc37_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_SUPER_PHYSICAL_ATTACK));
         _loc38_ = Number(this.getValue(PetBattlePropertyType.EQUIPMENTS_SUPER_PHYSICAL_ATTACK));
         _loc39_ = this.getValue(PetBattlePropertyType.PERCENT_SUPER_PHYSICAL_ATTACK) + 1;
         _loc40_ = _loc36_ * 0.12 * _loc2_ + _loc37_ * 0.18 * _loc2_ + 20 * _loc2_ + _loc38_ + this.getValueDirectly(PetBattlePropertyType.EXT_SUPER_PHYSICAL_ATTACK);
         return _loc40_ * _loc39_;
      }
      if(param1 == PetBattlePropertyType.EXT_SUPER_PHYSICAL_DEFENCE)
      {
         _loc41_ = Number(this.getValue(PetBattlePropertyType.RACE_SUPER_PHYSICAL_DEFENCE));
         _loc42_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_SUPER_PHYSICAL_DEFENCE));
         _loc43_ = Number(this.getValue(PetBattlePropertyType.EQUIPMENTS_SUPER_PHYSICAL_DEFENCE));
         _loc44_ = this.getValue(PetBattlePropertyType.PERCENT_SUPER_PHYSICAL_DEFENCE) + 1;
         _loc45_ = _loc41_ * 0.12 * _loc2_ + _loc42_ * 0.18 * _loc2_ + _loc43_ + this.getValueDirectly(PetBattlePropertyType.EXT_SUPER_PHYSICAL_DEFENCE);
         return _loc45_ * _loc44_;
      }
      if(param1 == PetBattlePropertyType.EXT_SUPER_MAGIC_ATTACK)
      {
         _loc46_ = Number(this.getValue(PetBattlePropertyType.RACE_SUPER_MAGIC_ATTACK));
         _loc47_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_SUPER_MAGIC_ATTACK));
         _loc48_ = Number(this.getValue(PetBattlePropertyType.EQUIPMENTS_SUPER_MAGIC_ATTACK));
         _loc49_ = this.getValue(PetBattlePropertyType.PERCENT_SUPER_MAGIC_ATTACK) + 1;
         _loc50_ = _loc46_ * 0.12 * _loc2_ + _loc47_ * 0.18 * _loc2_ + 20 * _loc2_ + _loc48_ + this.getValueDirectly(PetBattlePropertyType.EXT_SUPER_MAGIC_ATTACK);
         return _loc50_ * _loc49_;
      }
      if(param1 == PetBattlePropertyType.EXT_SUPER_MAGIC_DEFENCE)
      {
         _loc51_ = Number(this.getValue(PetBattlePropertyType.RACE_SUPER_MAGIC_DEFENCE));
         _loc52_ = Number(this.getValue(PetBattlePropertyType.INDIVIDUAL_SUPER_MAGIC_DEFENCE));
         _loc53_ = Number(this.getValue(PetBattlePropertyType.EQUIPMENTS_SUPER_MAGIC_DEFENCE));
         _loc54_ = this.getValue(PetBattlePropertyType.PERCENT_SUPER_MAGIC_DEFENCE) + 1;
         _loc55_ = _loc51_ * 0.12 * _loc2_ + _loc52_ * 0.18 * _loc2_ + _loc53_ + this.getValueDirectly(PetBattlePropertyType.EXT_SUPER_MAGIC_DEFENCE);
         return _loc55_ * _loc54_;
      }
      if(param1 == PetBattlePropertyType.EXT_STRENGTHEN_POWER)
      {
         return this.getValueDirectly(PetBattlePropertyType.EXT_STRENGTHEN_POWER) + this.getValueDirectly(PetBattlePropertyType.EQUIPMENTS_STRENGTHEN_POWER);
      }
      if(param1 == PetBattlePropertyType.EXT_RESIST_POWER)
      {
         return this.getValueDirectly(PetBattlePropertyType.EXT_RESIST_POWER) + this.getValueDirectly(PetBattlePropertyType.EQUIPMENTS_RESIST_POWER);
      }
      return 0;
   }
   
   private function getValueDirectly(param1:PetBattlePropertyType) : Number
   {
      return this.pSource.getValue(param1);
   }
}
