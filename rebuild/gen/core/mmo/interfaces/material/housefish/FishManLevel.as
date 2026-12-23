// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.housefish
{
   import mmo.interfaces.ServiceContainer;
   
   public class FishManLevel
   {
      
      private var _level:int;
      
      private var _exp:int;
      
      private var _capacity:int;
      
      private var _consume:int;
      
      private var _count:int;
      
      public function FishManLevel(param1:int, param2:int, param3:int, param4:int, param5:int)
      {
         super();
         this._level = param1;
         this._exp = param2;
         this._capacity = param3;
         this._consume = param4;
         this._count = param5;
      }
      
      public static function getLevelByLevel(param1:int) : FishManLevel
      {
         var _loc4_:FishManLevel = null;
         var _loc2_:IHouseFishService = ServiceContainer.getService(IHouseFishService);
         var _loc3_:Array = _loc2_.getFishManLevels();
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.level == param1)
            {
               return _loc4_;
            }
         }
         return null;
      }
      
      public static function getLevelByExp(param1:int) : FishManLevel
      {
         var _loc5_:FishManLevel = null;
         var _loc2_:IHouseFishService = ServiceContainer.getService(IHouseFishService);
         var _loc3_:Array = _loc2_.getFishManLevels();
         var _loc4_:int = _loc3_.length - 1;
         while(_loc4_ >= 0)
         {
            _loc5_ = _loc3_[_loc4_];
            if(param1 >= _loc5_.exp)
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
      
      public function get exp() : int
      {
         return this._exp;
      }
      
      public function get capacity() : int
      {
         return this._capacity;
      }
      
      public function get consume() : int
      {
         return this._consume;
      }
      
      public function get birthCount() : int
      {
         return this._count;
      }
   }
}

