// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddy
{
   public class BuddyType
   {
      
      public static const GENERAL:int = 0;
      
      public static const CLOSE_FRIEND:int = 1;
      
      public static const BROTHER:int = 2;
      
      public static const BEST_BROTHER:int = 3;
      
      public static const LOVERS_BOY:int = 4;
      
      public static const LOVERS_GIRL:int = 5;
      
      public static const GROUP_DESC:Object = {
         0:"亲密好友",
         1:"我的同学",
         2:"普通好友",
         3:"其他",
         4:"知己",
         5:"基友",
         6:"兄弟"
      };
      
      public static const TYPE_DESC:Object = {
         0:"好友",
         1:"亲密好友",
         2:"兄弟",
         3:"基友",
         4:"小哥哥",
         5:"小姐姐"
      };
      
      public function BuddyType()
      {
         super();
      }
      
      public static function getTypeDescByGroupId(param1:int) : String
      {
         if(!GROUP_DESC.hasOwnProperty(param1.toString()))
         {
            return "";
         }
         return GROUP_DESC[param1];
      }
   }
}

