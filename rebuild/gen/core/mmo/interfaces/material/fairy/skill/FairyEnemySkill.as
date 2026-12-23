// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.skill
{
   public class FairyEnemySkill
   {
      
      private var _skillId:int;
      
      private var _skillName:String;
      
      private var _desc:String;
      
      private var _extData:Object;
      
      public function FairyEnemySkill(param1:int, param2:String, param3:String, param4:Object = null)
      {
         super();
         this._skillId = param1;
         this._skillName = param2;
         this._desc = param3;
         this._extData = param4;
      }
      
      public function get skillName() : String
      {
         return this._skillName;
      }
      
      public function get skillId() : int
      {
         return this._skillId;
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

