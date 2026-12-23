// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.strengthencombo
{
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public class StrengthenComboPutChecker
   {
      
      private var _reachedCheck:Function = null;
      
      private var _reachedTips:Function = null;
      
      private var _qualifiedCheck:Function = null;
      
      private var _unqualifiedTips:Function = null;
      
      private var _existCheck:Function = null;
      
      private var _filterFunc:Function = null;
      
      public function StrengthenComboPutChecker()
      {
         super();
      }
      
      private static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      public function setReached(param1:Function, param2:Function) : void
      {
         this._reachedCheck = param1;
         this._reachedTips = param2;
      }
      
      public function setQualified(param1:Function, param2:Function) : void
      {
         this._qualifiedCheck = param1;
         this._unqualifiedTips = param2;
      }
      
      public function setExist(param1:Function) : void
      {
         this._existCheck = param1;
      }
      
      public function setFilter(param1:Function) : void
      {
         this._filterFunc = param1;
      }
      
      public function checkCanPut(param1:PetBriefInfo) : Boolean
      {
         return this.checkFilter(param1) && this.checkExist(param1) && this.checkQualified(param1) && !this.checkReached(param1);
      }
      
      public function checkCanPutWithTips(param1:PetBriefInfo, param2:Function, param3:Boolean = true, param4:Boolean = true) : Boolean
      {
         if(!this.checkQualified(param1))
         {
            if(param3)
            {
               this.showTipsUnqualified(param1,param2);
            }
            return false;
         }
         if(this.checkReached(param1))
         {
            if(param4)
            {
               this.showTipsReached(param1,param2);
            }
            return false;
         }
         return true;
      }
      
      public function checkExist(param1:PetBriefInfo, param2:Boolean = true) : Boolean
      {
         if(this._existCheck != null && param1 != null)
         {
            return this._existCheck.apply(null,[param1]);
         }
         return param2;
      }
      
      public function checkReached(param1:PetBriefInfo, param2:Boolean = false) : Boolean
      {
         if(this._reachedCheck != null && param1 != null)
         {
            return this._reachedCheck.apply(null,[param1]);
         }
         return param2;
      }
      
      public function checkQualified(param1:PetBriefInfo, param2:Boolean = true) : Boolean
      {
         if(this._qualifiedCheck != null && param1 != null)
         {
            return this._qualifiedCheck.apply(null,[param1]);
         }
         return param2;
      }
      
      public function checkFilter(param1:PetBriefInfo) : Boolean
      {
         if(this._filterFunc != null && param1 != null)
         {
            return this._filterFunc.apply(null,[param1]);
         }
         return true;
      }
      
      public function showTipsReached(param1:PetBriefInfo, param2:Function) : void
      {
         if(Boolean(this._reachedTips))
         {
            applyCallback(this._reachedTips,[param1,param2]);
         }
         else
         {
            applyCallback(param2);
         }
      }
      
      public function showTipsUnqualified(param1:PetBriefInfo, param2:Function) : void
      {
         if(Boolean(this._unqualifiedTips))
         {
            applyCallback(this._unqualifiedTips,[param1,param2]);
         }
         else
         {
            applyCallback(param2);
         }
      }
   }
}

