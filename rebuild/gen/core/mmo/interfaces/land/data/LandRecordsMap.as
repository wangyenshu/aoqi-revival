// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.land.data
{
   public class LandRecordsMap
   {
      
      private static var _instance:LandRecordsMap;
      
      private var landRecordsMap:Array = [];
      
      public function LandRecordsMap(param1:SingletonEnforcer)
      {
         super();
      }
      
      public static function get instance() : LandRecordsMap
      {
         if(_instance == null)
         {
            _instance = new LandRecordsMap(new SingletonEnforcer());
         }
         return _instance;
      }
      
      public function pushOneRecords(param1:LandRecord) : void
      {
         this.landRecordsMap.push(param1);
      }
      
      public function spliceOneRecords(param1:String) : void
      {
         var _loc3_:LandRecord = null;
         var _loc2_:int = 0;
         while(_loc2_ < this.landRecordsMap.length)
         {
            _loc3_ = this.landRecordsMap[_loc2_];
            if(_loc3_.areaName == param1)
            {
               this.landRecordsMap.splice(_loc2_,1);
               break;
            }
            _loc2_++;
         }
      }
      
      public function isFirstLandOn(param1:String) : Boolean
      {
         var _loc3_:LandRecord = null;
         if(this.landRecordsMap == null)
         {
            return false;
         }
         if(this.landRecordsMap.length == 0)
         {
            return false;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this.landRecordsMap.length)
         {
            _loc3_ = this.landRecordsMap[_loc2_];
            if(_loc3_.areaName == param1)
            {
               return _loc3_.firstLand;
            }
            _loc2_++;
         }
         return false;
      }
   }
}

class SingletonEnforcer
{
   
   public function SingletonEnforcer()
   {
      super();
   }
}
