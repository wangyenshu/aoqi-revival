// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import mmo.interfaces.ServiceContainer;
   
   public class WeatherLevel
   {
      
      private var _level:int;
      
      private var _exp:int;
      
      private var _max:Boolean;
      
      public function WeatherLevel(param1:int, param2:int, param3:Boolean)
      {
         super();
         this._level = param1;
         this._exp = param2;
         this._max = param3;
      }
      
      public static function getWeatherLevelFromExp(param1:int) : WeatherLevel
      {
         var _loc5_:WeatherLevel = null;
         var _loc2_:IPlantService = ServiceContainer.getService(IPlantService);
         var _loc3_:Array = _loc2_.getWeatherLevels();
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
      
      public static function getWeatherLevel(param1:int) : WeatherLevel
      {
         var _loc4_:WeatherLevel = null;
         var _loc2_:IPlantService = ServiceContainer.getService(IPlantService);
         var _loc3_:Array = _loc2_.getWeatherLevels();
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.level == param1)
            {
               return _loc4_;
            }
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
      
      public function get upgradeExp() : int
      {
         if(this._max)
         {
            return 0;
         }
         var _loc1_:WeatherLevel = WeatherLevel.getWeatherLevel(this._level + 1);
         return _loc1_.needExp - this._exp;
      }
      
      public function get isMaxLevel() : Boolean
      {
         return this._max;
      }
   }
}

