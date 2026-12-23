// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import mmo.interfaces.ServiceContainer;
   
   public class FarmLevel
   {
      
      private var _level:int;
      
      private var _exp:int;
      
      private var _land:int;
      
      public function FarmLevel(param1:int, param2:int, param3:int)
      {
         super();
         this._level = param1;
         this._exp = param2;
         this._land = param3;
      }
      
      public static function getFarmLevel(param1:int) : FarmLevel
      {
         var _loc4_:FarmLevel = null;
         var _loc2_:IPlantService = ServiceContainer.getService(IPlantService);
         var _loc3_:Array = _loc2_.getFarmLevels();
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.level == param1)
            {
               return _loc4_;
            }
         }
         return null;
      }
      
      public static function getLevelFromExp(param1:int) : int
      {
         return getFarmLevelFromExp(param1).level;
      }
      
      public static function getFarmLevelFromExp(param1:int) : FarmLevel
      {
         var _loc5_:FarmLevel = null;
         var _loc2_:IPlantService = ServiceContainer.getService(IPlantService);
         var _loc3_:Array = _loc2_.getFarmLevels();
         var _loc4_:int = _loc3_.length - 1;
         while(_loc4_ >= 0)
         {
            _loc5_ = _loc3_[_loc4_];
            if(param1 >= _loc5_.needExp)
            {
               return _loc5_;
            }
            _loc4_--;
         }
         return null;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get needExp() : int
      {
         return this._exp;
      }
      
      public function get maxLand() : int
      {
         return this._land;
      }
   }
}

