// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddomain
{
   public class BudDomainExpandDefine
   {
      
      private var _domainId:int = 0;
      
      private var _score:int = 0;
      
      private var _diamond:int = 0;
      
      private var _requiredLevel:int = 0;
      
      public function BudDomainExpandDefine(param1:int, param2:int, param3:int, param4:int)
      {
         super();
         this._domainId = param1;
         this._score = param2;
         this._diamond = param3;
         this._requiredLevel = param4;
      }
      
      public function get domainId() : int
      {
         return this._domainId;
      }
      
      public function get score() : int
      {
         return this._score;
      }
      
      public function get diamond() : int
      {
         return this._diamond;
      }
      
      public function get requiredLevel() : int
      {
         return this._requiredLevel;
      }
   }
}

