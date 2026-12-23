// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   public class SplitUtil
   {
      
      public function SplitUtil()
      {
         super();
      }
      
      public static function splitToInt(param1:String, param2:String) : Array
      {
         return split(param1,param2,int);
      }
      
      public static function splitToNumber(param1:String, param2:String) : Array
      {
         return split(param1,param2,Number);
      }
      
      public static function split(param1:String, param2:String, param3:Class) : Array
      {
         var _loc4_:Array = [];
         if(param1 == null || param1.length == 0)
         {
            return _loc4_;
         }
         var _loc5_:Array = param1.split(param2);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc4_.push(param3(_loc5_[_loc6_]));
            _loc6_++;
         }
         return _loc4_;
      }
   }
}

