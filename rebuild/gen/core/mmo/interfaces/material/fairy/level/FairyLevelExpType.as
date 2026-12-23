// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.level
{
   public class FairyLevelExpType
   {
      
      private var _level:int;
      
      private var _typeList:Array;
      
      public function FairyLevelExpType(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int)
      {
         super();
         this._level = param1;
         this._typeList = [];
         this._typeList.push(param2);
         this._typeList.push(param3);
         this._typeList.push(param4);
         this._typeList.push(param5);
         this._typeList.push(param6);
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get typeList() : Array
      {
         return this._typeList;
      }
   }
}

