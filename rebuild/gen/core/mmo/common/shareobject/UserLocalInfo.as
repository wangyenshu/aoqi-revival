// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.shareobject
{
   public class UserLocalInfo
   {
      
      public var myName:String;
      
      public var myPassword:String;
      
      public var mySceneName:String;
      
      public var isRememberMyName:Boolean;
      
      public var isRememberMyPassword:Boolean;
      
      public var myAvatar:String;
      
      public var isAutoLogin:Boolean;
      
      public var token:String;
      
      public var QQOpenId:String;
      
      public var QQNickName:String;
      
      public var QQGender:String;
      
      public function UserLocalInfo(param1:String = "", param2:String = "", param3:String = "", param4:Boolean = false, param5:Boolean = false, param6:String = "", param7:Boolean = false, param8:String = "", param9:String = "", param10:String = "", param11:String = "")
      {
         super();
         this.myName = param1;
         this.myPassword = param2;
         this.mySceneName = param3;
         this.isRememberMyName = param4;
         this.isRememberMyPassword = param5;
         this.myAvatar = param6;
         this.isAutoLogin = param7;
         this.token = param8;
         this.QQOpenId = param9;
         this.QQNickName = param10;
         this.QQGender = param11;
      }
      
      public function isNeedToRecord() : Boolean
      {
         return this.isRememberMyName || this.isRememberMyPassword || this.isAutoLogin || this.isQQLogin;
      }
      
      public function get isQQLogin() : Boolean
      {
         return this.QQOpenId != null && this.QQOpenId != "";
      }
      
      public function get loginWay() : String
      {
         if(this.isRememberMyPassword)
         {
            return "auto";
         }
         if(!this.isRememberMyPassword && this.isRememberMyName)
         {
            return "rememberName";
         }
         return "manual";
      }
      
      public function clearPassword() : void
      {
         if(this.isRememberMyPassword || this.isAutoLogin)
         {
            return;
         }
         this.myPassword = "";
         this.token = "";
      }
   }
}

