// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.user
{
   public class UserInfo
   {
      
      public static var userId:int;
      
      public static var userName:String;
      
      public static var nickName:String;
      
      public static var password:String;
      
      public static var sessionId:String;
      
      public static var userState:int;
      
      public static var mType:int;
      
      public static var vipEndDate:Date;
      
      public static var zoneWholeName:String;
      
      public static var zoneIndex:String;
      
      public static var serverIP:String;
      
      public static var port:int;
      
      public static var userIp:String;
      
      public static var accountType:int;
      
      public static var registerDays:int;
      
      public static var hasGiftCard:Boolean;
      
      public static var QQNickName:String;
      
      public static var WXNickName:String;
      
      public static var weakPwd:Boolean;
      
      private static var nppasStatus:int;
      
      private static var realNameState:int;
      
      public static var isFirstTimeLogin:Boolean;
      
      public static const ACCOUNT_TYPE_UNKNOWN:int = 0;
      
      public static const ACCOUNT_TYPE_DUODUOID:int = 1;
      
      public static const ACCOUNT_TYPE_MOBILE:int = 2;
      
      public static const ACCOUNT_TYPE_EMAIL:int = 3;
      
      public static const NPPAS_NEVER:int = -1;
      
      public static const NPPAS_PASS:int = 0;
      
      public static const NPPAS_ING:int = 1;
      
      public static const NPPAS_FAIL:int = 2;
      
      public static const RNS_NO_PASS:int = 2;
      
      public static const RNS_PASS:int = 0;
      
      public static const RNS_ING:int = 1;
      
      public function UserInfo()
      {
         super();
      }
      
      public static function checkCanTalk() : Boolean
      {
         if(userState == 2)
         {
            return false;
         }
         return true;
      }
      
      public static function get isRealName() : Boolean
      {
         return isNPPASStatus(NPPAS_PASS);
      }
      
      public static function get isRealNameIng() : Boolean
      {
         return isNPPASStatus(NPPAS_ING);
      }
      
      public static function get isRealNameNever() : Boolean
      {
         return isNPPASStatus(NPPAS_NEVER);
      }
      
      public static function get isRealNameFail() : Boolean
      {
         return isNPPASStatus(NPPAS_FAIL);
      }
      
      public static function isNPPASStatus(param1:int) : Boolean
      {
         return nppasStatus == param1;
      }
      
      public static function setNPPASStatus(param1:int) : void
      {
         nppasStatus = param1;
      }
      
      public static function isRNState(param1:int) : Boolean
      {
         return realNameState == param1;
      }
      
      public static function setRNState(param1:int) : void
      {
         realNameState = param1;
      }
   }
}

