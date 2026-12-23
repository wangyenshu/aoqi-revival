// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dragonsoul
{
   public class DragonSoulLevel
   {
      
      private var _level:int = 0;
      
      private var _stoneNum:int = 0;
      
      private var _goldNum:int = 0;
      
      public function DragonSoulLevel(param1:int, param2:int, param3:int)
      {
         super();
         this._level = param1;
         this._stoneNum = param2;
         this._goldNum = param3;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get stoneNum() : int
      {
         return this._stoneNum;
      }
      
      public function get goldNum() : int
      {
         return this._goldNum;
      }
   }
}

