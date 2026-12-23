// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import mmo.interfaces.ServiceContainer;
   
   public class FarmLand
   {
      
      private var _index:int;
      
      private var _level:int;
      
      private var _consume:int;
      
      private var _rmbConsume:int;
      
      private var _goldConsume:int;
      
      private var _bonus:String;
      
      private var _exp:*;
      
      public function FarmLand(param1:int, param2:int, param3:int, param4:int, param5:int, param6:String, param7:int)
      {
         super();
         this._index = param1;
         this._level = param2;
         this._consume = param3;
         this._rmbConsume = param4;
         this._goldConsume = param5;
         this._bonus = param6;
         this._exp = param7;
      }
      
      public static function getFarmLandByIndex(param1:int) : FarmLand
      {
         var _loc2_:IPlantService = ServiceContainer.getService(IPlantService);
         return _loc2_.getFarmLandByIndex(param1);
      }
      
      public function get landIndex() : int
      {
         return this._index;
      }
      
      public function get useLevel() : int
      {
         return this._level;
      }
      
      public function get consume() : int
      {
         return this._consume;
      }
      
      public function get rmbConsume() : int
      {
         return this._rmbConsume;
      }
      
      public function get goldConsume() : int
      {
         return this._goldConsume;
      }
      
      public function get expBonus() : int
      {
         return this._exp;
      }
   }
}

