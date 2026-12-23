// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.login
{
   import flash.events.Event;
   
   public class LoginEvent extends Event
   {
      
      public static const USERNMAE_CHOOSE:String = "onUserNameChoose";
      
      public static const LOGIN_SUCCESS:String = "onLoginSuccess";
      
      public static const CAPTCHA_ERROR:String = "onCaptchaError";
      
      public static const SWICTH_ZONE_SUCC:String = "onSwicthZoneSucc";
      
      public var params:Object;
      
      public function LoginEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
   }
}

