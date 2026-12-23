// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.parse
{
   public class ASObjectArrayParse
   {
      
      public function ASObjectArrayParse()
      {
         super();
      }
      
      public static function parseArray(param1:Array, param2:Class) : Array
      {
         var _loc5_:IParse = null;
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc5_ = new param2() as IParse;
            _loc5_.parse(param1[_loc4_]);
            _loc3_.push(_loc5_);
            _loc4_++;
         }
         return _loc3_;
      }
   }
}

