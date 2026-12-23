// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.customformation.v3
{
   import mmo.common.aoqi.component.customformation.AQCustomFormationData;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.formation.Formation;
   
   public class AQCustomFormationDataV3 extends AQCustomFormationData
   {
      
      public function AQCustomFormationDataV3(param1:Function, param2:String, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
      
      override protected function getInitFormationList() : Array
      {
         var _loc1_:Array = this.getRawCacheFormations();
         var _loc2_:Array = this.sourceFormations();
         if(_loc1_.length == _loc2_.length && this.updateCache(_loc1_,_loc2_))
         {
            return _loc1_;
         }
         return _loc2_;
      }
      
      protected function getRawCacheFormations() : Array
      {
         var cacheObj:Object = LocalStore.getValue(_cacheFormationKey,UserInfo.userName);
         if(cacheObj == null)
         {
            return [];
         }
         return cacheObj["formationList"].map(function(param1:Object, param2:int, ... rest):*
         {
            return Formation.buildFormationFromCacheObj(param1);
         });
      }
      
      protected function sourceFormations() : Array
      {
         return this.playersCopies;
      }
      
      protected function get playersCopies() : Array
      {
         var _loc2_:Formation = null;
         var _loc1_:Array = [];
         for each(_loc2_ in _formationSvc.getFormationsAvailable())
         {
            _loc1_.push(_loc2_.clone());
         }
         return _loc1_;
      }
      
      protected function getAnEmptyNonaform(param1:int) : Formation
      {
         var _loc2_:int = 11 + param1;
         return new Formation(_loc2_,10,"0#0#0#0#0#0#0#0#0");
      }
      
      private function updateCache(param1:Array, param2:Array) : Boolean
      {
         var _loc4_:Formation = null;
         var _loc5_:Formation = null;
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_];
            _loc5_ = this.findFormFrom(param2,_loc4_.id,_loc4_.planId);
            if(_loc5_ == null)
            {
               return false;
            }
            _loc4_.name = _loc5_.name;
            _loc3_++;
         }
         return true;
      }
      
      private function findFormFrom(param1:Array, param2:int, param3:int) : Formation
      {
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            if(param1[_loc4_].id == param2 && param1[_loc4_].planId == param3)
            {
               return param1[_loc4_];
            }
            _loc4_++;
         }
         return null;
      }
   }
}

