// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.stargod
{
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public class StarGodEffect
   {
      
      private static const ABILITY:Array = ["","physicalAttack","magicAttack","ultimateAttack","","maxHp","","","","","physicalDefence","magicDefence","ultimateDefence","","","","superPhysicalAttack","superMagicAttack","superPhysicalDefence","superMagicDefence","","",""];
      
      private static const ATTACK_RELATIVE:Array = [StarGodEffectPropertyType.MAXHP,StarGodEffectPropertyType.PHYSICALATTACK,StarGodEffectPropertyType.PHYSICALDEFENCE,StarGodEffectPropertyType.MAGICATTACK,StarGodEffectPropertyType.MAGICDEFENCE,StarGodEffectPropertyType.ULTIMATEATTACK,StarGodEffectPropertyType.ULTIMATEDEFENCE,StarGodEffectPropertyType.SUPER_PHYSICALATTACK,StarGodEffectPropertyType.SUPER_PHYSICALDEFENCE,StarGodEffectPropertyType.SUPER_MAGICATTACK,StarGodEffectPropertyType.SUPER_MAGICDEFENCE];
      
      private var _property:int;
      
      private var _effect:Number;
      
      public function StarGodEffect(param1:int, param2:Number)
      {
         super();
         this._property = param1;
         this._effect = param2;
      }
      
      public static function getEffectByPetWithSpecProperty(param1:PetBriefInfo, param2:int, param3:Vector.<StarGodEffect>) : int
      {
         var _loc4_:Number = 0;
         var _loc5_:int = 0;
         while(_loc5_ < param3.length)
         {
            if(param3[_loc5_]._property == param2)
            {
               _loc4_ += param3[_loc5_].effect;
            }
            _loc5_++;
         }
         if(_loc4_ == 0)
         {
            return 0;
         }
         var _loc6_:String = ABILITY[param2];
         return Math.floor(param1[_loc6_] / (1 + _loc4_) * _loc4_);
      }
      
      public function get property() : int
      {
         return this._property;
      }
      
      public function get effect() : Number
      {
         return this._effect;
      }
      
      public function getEffectByPet(param1:PetBriefInfo) : Number
      {
         var _loc2_:String = null;
         if(ATTACK_RELATIVE.indexOf(this.property) != -1 && this.effect < 1)
         {
            _loc2_ = ABILITY[this.property];
            return int(param1[_loc2_] / (1 + this.effect) * this.effect);
         }
         return this.effect;
      }
   }
}

