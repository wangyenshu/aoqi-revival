// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   public class FarmLevelUp
   {
      
      private var _level:int;
      
      private var _goldPerExp:int;
      
      public function FarmLevelUp(param1:int, param2:int)
      {
         super();
         this._level = param1;
         this._goldPerExp = param2;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get goldPerExp() : int
      {
         return this._goldPerExp;
      }
   }
}

