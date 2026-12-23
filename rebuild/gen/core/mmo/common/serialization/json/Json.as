// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.serialization.json
{
   public class Json
   {
      
      public function Json()
      {
         super();
      }
      
      public static function encode(param1:Object) : String
      {
         var _loc2_:JsonEncoder = new JsonEncoder(param1);
         return _loc2_.getString();
      }
      
      public static function decode(param1:String) : *
      {
         var _loc2_:JsonDecoder = new JsonDecoder(param1);
         return _loc2_.getValue();
      }
   }
}

