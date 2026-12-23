// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   public class Uint
   {
      
      private var _value:uint;
      
      public function Uint(param1:uint)
      {
         super();
         this._value = param1;
      }
      
      private static function unwrap(param1:*) : uint
      {
         if(param1 is Uint)
         {
            return (param1 as Uint)._value;
         }
         return param1;
      }
      
      public function get value() : uint
      {
         return this._value;
      }
      
      public function justMatch(param1:*) : Boolean
      {
         return (this._value & unwrap(param1)) != 0;
      }
      
      public function onlyMatch(param1:*) : Boolean
      {
         return this._value == unwrap(param1);
      }
      
      public function anyMatch(... rest) : Boolean
      {
         var _loc2_:int = 0;
         while(_loc2_ < rest.length)
         {
            if((this._value & unwrap(rest[_loc2_])) != 0)
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      public function allMatch(... rest) : Boolean
      {
         var _loc2_:int = 0;
         while(_loc2_ < rest.length)
         {
            if((this._value & unwrap(rest[_loc2_])) == 0)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
   }
}

