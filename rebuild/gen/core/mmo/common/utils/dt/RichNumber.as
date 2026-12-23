// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   public class RichNumber
   {
      
      private static function UINT_TO_BOOL(... rest):Boolean
      {
         return uint(rest[0]) > 0;
      }
      private var _num:uint;
      
      public function RichNumber(param1:uint)
      {
         super();
         this._num = param1;
      }
      
      public static function toUintArray(param1:uint, param2:uint, param3:uint) : Array
      {
         var _loc4_:Array = new Array(param2);
         var _loc5_:RichNumber = new RichNumber(param1);
         var _loc6_:int = 0;
         while(_loc6_ < _loc4_.length)
         {
            switch(param3)
            {
               case 2:
                  _loc4_[_loc6_] = _loc5_.binGet(_loc6_);
                  break;
               case 10:
                  _loc4_[_loc6_] = _loc5_.decGet(_loc6_);
                  break;
               default:
                  throw new Error("Not support radix: " + param3);
            }
            _loc6_++;
         }
         return _loc4_;
      }
      
      public static function toUintVector(param1:uint, param2:uint, param3:uint) : Vector.<uint>
      {
         return Vector.<uint>(toUintArray(param1,param2,param3));
      }
      
      public static function toBoolArray(param1:uint, param2:uint, param3:uint) : Array
      {
         return toUintArray(param1,param2,param3).map(UINT_TO_BOOL);
      }
      
      public static function toBoolVector(param1:uint, param2:uint, param3:uint) : Vector.<Boolean>
      {
         return Vector.<Boolean>(toBoolArray(param1,param2,param3));
      }
      
      public function orgGet() : uint
      {
         return this._num;
      }
      
      public function orgSet(param1:uint) : void
      {
         this._num = param1;
      }
      
      public function binGet(param1:uint) : uint
      {
         return 1 & this._num >>> param1;
      }
      
      public function binSet(param1:uint, param2:uint) : void
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         if(param1 < 32 - 1)
         {
            _loc3_ = uint(4294967295 >>> param1 + 1 << param1 + 1);
         }
         if(param1 > 0)
         {
            _loc4_ = uint(~(4294967295 >>> param1 << param1));
         }
         this._num = this._num & (_loc3_ | _loc4_ | param2 << param1) | param2 << param1;
      }
      
      public function decGet(param1:uint) : uint
      {
         return this._num / Math.pow(10,param1) % 10;
      }
      
      public function decSet(param1:uint, param2:uint) : void
      {
         var _loc3_:uint = this._num / Math.pow(10,param1 + 1);
         var _loc4_:uint = this._num % Math.pow(10,param1);
         this._num = _loc3_ * Math.pow(10,param1 + 1) + param2 % 10 * Math.pow(10,param1) + _loc4_;
      }
      
      public function toString(param1:* = 10) : String
      {
         return this._num.toString(param1);
      }
   }
}

