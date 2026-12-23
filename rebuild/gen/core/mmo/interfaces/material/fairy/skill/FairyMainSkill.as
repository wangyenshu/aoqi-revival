// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.skill
{
   public class FairyMainSkill
   {
      
      private var _skillId:int;
      
      private var _name:String;
      
      private var _maxLevel:int;
      
      private var _desc:String;
      
      private var _extData:Object;
      
      private var _fightRate:int;
      
      public function FairyMainSkill(param1:int, param2:String, param3:int, param4:int, param5:Object = null)
      {
         super();
         this._skillId = param1;
         this._name = param2;
         this._maxLevel = param3;
         this._desc = this.desc;
         this._extData = param5;
         this._fightRate = param4;
      }
      
      public function get fightRate() : int
      {
         return this._fightRate;
      }
      
      public function get skillId() : int
      {
         return this._skillId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get maxLevel() : int
      {
         return this._maxLevel;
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

