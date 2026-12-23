// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland
{
   public class HomelandMemberType
   {
      
      public static const NOT_HOMELAND_MEMBER:int = 0;
      
      public static const PATRIARCH:int = 1;
      
      public static const VICE_PATRIARCH:int = 2;
      
      public static const HONOR_RESIDENT:int = 3;
      
      public static const RESIDENT:int = 4;
      
      private static var memberTypeName:Object = {
         "1":"园长",
         "2":"副园长",
         "3":"荣誉居民",
         "4":"居民"
      };
      
      public function HomelandMemberType()
      {
         super();
      }
      
      public static function getMemberTypeName(param1:int) : String
      {
         return memberTypeName[param1];
      }
   }
}

