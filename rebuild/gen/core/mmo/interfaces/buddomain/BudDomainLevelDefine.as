// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddomain
{
   public class BudDomainLevelDefine
   {
      
      private var _level:int = 0;
      
      private var _requireExp:int = 0;
      
      public function BudDomainLevelDefine(param1:int, param2:int)
      {
         super();
         this._level = param1;
         this._requireExp = param2;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get requireExp() : int
      {
         return this._requireExp;
      }
   }
}

