// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.item
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   
   public class ItemForBadge extends Item
   {
      
      private var _raceIds:String;
      
      private var _link:String;
      
      private var _onlyInDebug:Boolean;
      
      public function ItemForBadge(param1:int, param2:String, param3:int, param4:int, param5:Boolean, param6:int, param7:int, param8:Boolean, param9:int, param10:String, param11:String, param12:String, param13:int, param14:String = "")
      {
         super(param1,param2,param3,param4,param5,param6,param7,param8,param9,param10,param14);
         this._raceIds = param12;
         this._link = param11;
         this._onlyInDebug = param13 == 1;
      }
      
      public function get raceIds() : Array
      {
         var _loc1_:Array = this._raceIds.split(",");
         var _loc2_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc3_:int = _loc1_.length - 1;
         while(_loc3_ >= 0)
         {
            if(_loc2_.getDataItemByRaceId(int(_loc1_[_loc3_])).isTesting)
            {
               _loc1_.splice(_loc3_,1);
            }
            _loc3_--;
         }
         return _loc1_;
      }
      
      public function get link() : String
      {
         return this._link;
      }
      
      public function get onlyInDebug() : *
      {
         return this._onlyInDebug;
      }
   }
}

