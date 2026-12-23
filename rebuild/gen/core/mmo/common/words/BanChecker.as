// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.words
{
   import mmo.common.user.UserInfo;
   
   public class BanChecker implements IChecker
   {
      
      public function BanChecker()
      {
         super();
      }
      
      public function check(param1:String) : Boolean
      {
         if(UserInfo.userState == 2)
         {
            return false;
         }
         return true;
      }
      
      public function getFailResult() : int
      {
         return InputChecker.RESULT_BAN;
      }
   }
}

