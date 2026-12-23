// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.level
{
   public class FairyLevel
   {
      
      private var _id:int;
      
      private var _level:int;
      
      private var _attack:int;
      
      private var _recover:int;
      
      private var _hp:int;
      
      private var _needExp:int;
      
      private var _affordExp:int;
      
      public function FairyLevel(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int)
      {
         super();
         this._id = param1;
         this._level = param2;
         this._attack = param3;
         this._recover = param4;
         this._hp = param5;
         this._needExp = param6;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get attack() : int
      {
         return this._attack;
      }
      
      public function get recover() : int
      {
         return this._recover;
      }
      
      public function get hp() : int
      {
         return this._hp;
      }
      
      public function get needExp() : int
      {
         return this._needExp;
      }
      
      public function get affordExp() : int
      {
         return this._affordExp;
      }
   }
}

