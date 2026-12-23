// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetBattleProperty
   {
      
      private static const propertyDescArr:Array = ["生命","物攻","物防","魔攻","魔防","超攻","超防","速度","超物攻","超物防","超魔攻","超魔防"];
      
      private var _info:String;
      
      private var _maxHp:int;
      
      private var _physicalAttack:int;
      
      private var _physicalDefence:int;
      
      private var _magicAttack:int;
      
      private var _magicDefence:int;
      
      private var _ultimateAttack:int;
      
      private var _ultimateDefence:int;
      
      private var _speed:int;
      
      private var _superPhysicalAttack:int;
      
      private var _superPhysicalDefence:int;
      
      private var _superMagicAttack:int;
      
      private var _superMagicDefence:int;
      
      public function PetBattleProperty(param1:String)
      {
         var _loc2_:Array = null;
         super();
         this._info = param1;
         if(param1 != null)
         {
            _loc2_ = param1.split("#");
            this._maxHp = parseInt(_loc2_[0]);
            this._physicalAttack = parseInt(_loc2_[1]);
            this._physicalDefence = parseInt(_loc2_[2]);
            this._magicAttack = parseInt(_loc2_[3]);
            this._magicDefence = parseInt(_loc2_[4]);
            this._ultimateAttack = parseInt(_loc2_[5]);
            this._ultimateDefence = parseInt(_loc2_[6]);
            this._speed = parseInt(_loc2_[7]);
            this._superPhysicalAttack = parseInt(_loc2_[8]);
            this._superPhysicalDefence = parseInt(_loc2_[9]);
            this._superMagicAttack = parseInt(_loc2_[10]);
            this._superMagicDefence = parseInt(_loc2_[11]);
         }
      }
      
      public static function getPropertyDescByPropertyId(param1:int) : String
      {
         return propertyDescArr[param1];
      }
      
      public function getPropertyByPropertyId(param1:int) : int
      {
         var _loc2_:Array = this._info.split("#");
         return parseInt(_loc2_[param1]);
      }
      
      public function get maxHp() : int
      {
         if(this._maxHp > int.MAX_VALUE)
         {
            this._maxHp = int.MAX_VALUE;
         }
         return this._maxHp;
      }
      
      public function get physicalAttack() : int
      {
         return this._physicalAttack;
      }
      
      public function get physicalDefence() : int
      {
         return this._physicalDefence;
      }
      
      public function get magicAttack() : int
      {
         return this._magicAttack;
      }
      
      public function get magicDefence() : int
      {
         return this._magicDefence;
      }
      
      public function get ultimateAttack() : int
      {
         return this._ultimateAttack;
      }
      
      public function get ultimateDefence() : int
      {
         return this._ultimateDefence;
      }
      
      public function get speed() : int
      {
         return this._speed;
      }
      
      public function get superPhysicalAttack() : int
      {
         return this._superPhysicalAttack;
      }
      
      public function get superPhysicalDefence() : int
      {
         return this._superPhysicalDefence;
      }
      
      public function get superMagicAttack() : int
      {
         return this._superMagicAttack;
      }
      
      public function get superMagicDefence() : int
      {
         return this._superMagicDefence;
      }
   }
}

