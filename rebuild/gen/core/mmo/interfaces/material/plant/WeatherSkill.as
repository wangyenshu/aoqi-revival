// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import mmo.interfaces.ServiceContainer;
   
   public class WeatherSkill
   {
      
      private var _id:int;
      
      private var _llevel:int;
      
      private var _diamond:int;
      
      private var _name:String;
      
      private var _desc:String;
      
      public function WeatherSkill(param1:int, param2:int, param3:int, param4:String, param5:String)
      {
         super();
         this._id = param1;
         this._llevel = param2;
         this._diamond = param3;
         this._name = param4;
         this._desc = param5;
      }
      
      public static function getWeatherSkill(param1:int) : WeatherSkill
      {
         var _loc4_:WeatherSkill = null;
         var _loc2_:IPlantService = ServiceContainer.getService(IPlantService);
         var _loc3_:Array = _loc2_.getWeatherSkills();
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.skillId == param1)
            {
               return _loc4_;
            }
         }
         return null;
      }
      
      public function get skillId() : int
      {
         return this._id;
      }
      
      public function get learnLevel() : int
      {
         return this._llevel;
      }
      
      public function get displayDiamond() : int
      {
         return this._diamond;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get description() : String
      {
         return this._desc;
      }
   }
}

