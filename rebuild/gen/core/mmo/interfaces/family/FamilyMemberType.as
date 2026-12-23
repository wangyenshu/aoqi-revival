// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.family
{
   public class FamilyMemberType
   {
      
      public static const NOT_FAMILY_MEMBER:int = 0;
      
      public static const CHIEF:int = 1;
      
      public static const VICE_CHIEF:int = 2;
      
      public static const PATRIARCH:int = 3;
      
      public static const GENERAL:int = 4;
      
      public static const ELITE:int = 5;
      
      public static const NORMAL_MEMBER:int = 6;
      
      public static const PHOSPHERUS:int = 7;
      
      public static const MORNING_STAR:int = 8;
      
      private static var memberTypeName:Object = {
         "1":"族长",
         "2":"副族长",
         "3":"元老",
         "4":"将军",
         "5":"精英",
         "6":"成员",
         "7":"启明星",
         "8":"晨星"
      };
      
      public function FamilyMemberType()
      {
         super();
      }
      
      public static function getMemberTypeName(param1:int) : String
      {
         return memberTypeName[param1];
      }
   }
}

