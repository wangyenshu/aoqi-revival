// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   import flash.events.EventDispatcher;
   
   public class SignInClient extends EventDispatcher
   {
      
      public static const cmdGetSigleSignInData:String = "39_0";
      
      public static const cmdCheckGiftBagStatus:String = "39_1";
      
      public static const cmdGainGiftBag:String = "39_2";
      
      public static const cmdSignInOnly:String = "39_3";
      
      public static const cmdGetSignInGiftBag:String = "39_4";
      
      public static const cmdSignInByMaterial:String = "39_5";
      
      private static const extName:String = "SignInExtension";
      
      public static var intance:SignInClient = new SignInClient();
      
      public function SignInClient()
      {
         super();
      }
      
      public function getSigleSignInData(param1:int) : void
      {
         this.sendXtMsg(cmdGetSigleSignInData,{"sii":param1});
      }
      
      public function checkGiftGet() : void
      {
         this.sendXtMsg(cmdCheckGiftBagStatus);
      }
      
      public function signInOnly(param1:int) : *
      {
         this.sendXtMsg(cmdSignInOnly,{"sii":param1});
      }
      
      public function getSignInGiftBag(param1:int, param2:int, param3:int) : *
      {
         this.sendXtMsg(cmdGetSignInGiftBag,{
            "sii":param1,
            "gi":param2,
            "ci":param3
         });
      }
      
      public function getGift(param1:int, param2:int) : void
      {
         this.sendXtMsg(cmdGainGiftBag,{
            "sii":param1,
            "ci":param2
         });
      }
      
      public function signInByMaterial(param1:int, param2:int, param3:int = 0) : void
      {
         this.sendXtMsg(cmdSignInByMaterial,{
            "s":param1,
            "n":param2,
            "c":param3
         });
      }
      
      private function sendXtMsg(param1:String, param2:Object = null) : void
      {
         SocketClient.instance.sendXtMessage(extName,param1,param2);
      }
   }
}

