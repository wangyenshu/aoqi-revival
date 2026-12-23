// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.level
{
   public class FairyMainSkillLevel
   {
      
      private var _skillId:int;
      
      private var _level:int;
      
      private var _skillDec:String;
      
      private var _normalRonud:int;
      
      private var _initRonud:int;
      
      private var _buffIds:Array;
      
      public function FairyMainSkillLevel(param1:int, param2:int, param3:String, param4:int, param5:int, param6:String)
      {
         super();
         this._skillId = param1;
         this._level = param2;
         this._normalRonud = param5;
         this._initRonud = param4;
         this._buffIds = param6.split("#");
         this._skillDec = param3;
      }
      
      public function get skillId() : int
      {
         return this._skillId;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get desc() : String
      {
         return this._skillDec;
      }
      
      public function get round() : int
      {
         return this._initRonud;
      }
      
      public function get loopRound() : int
      {
         return this._normalRonud;
      }
      
      public function get buffIds() : Array
      {
         return this._buffIds;
      }
   }
}

