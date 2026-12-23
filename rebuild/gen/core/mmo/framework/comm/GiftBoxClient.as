// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class GiftBoxClient
   {
      
      private static var _instance:GiftBoxClient;
      
      private static const EXTENSION_NAME:String = "GiftBoxExtension";
      
      public static const cmdGetInfo:String = "98_1";
      
      public static const cmdSendGiftByName:String = "98_2";
      
      public static const cmdSendGiftByUserId:String = "98_3";
      
      public static const cmdGetGift:String = "98_4";
      
      public static const cmdGetAllGift:String = "98_5";
      
      public function GiftBoxClient()
      {
         super();
      }
      
      public static function get instance() : GiftBoxClient
      {
         if(_instance == null)
         {
            _instance = new GiftBoxClient();
         }
         return _instance;
      }
      
      public function getInfo() : void
      {
         this.sendXtMessage(cmdGetInfo);
      }
      
      public function sendGiftByName(param1:String, param2:int, param3:Boolean, param4:int, param5:String = null) : void
      {
         this.sendXtMessage(cmdSendGiftByName,{
            "n":param1,
            "di":param2,
            "b":param3,
            "ci":param4,
            "ext":param5
         });
      }
      
      public function sendGiftByUserId(param1:int, param2:int, param3:Boolean, param4:int, param5:String = null) : void
      {
         this.sendXtMessage(cmdSendGiftByUserId,{
            "u":param1,
            "di":param2,
            "b":param3,
            "ci":param4,
            "ext":param5
         });
      }
      
      public function getGift(param1:int, param2:int) : void
      {
         this.sendXtMessage(cmdGetGift,{
            "gi":param1,
            "ci":param2
         });
      }
      
      public function getAllGift(param1:int) : void
      {
         this.sendXtMessage(cmdGetAllGift,{"ci":param1});
      }
      
      private function sendXtMessage(param1:String, param2:Object = null) : *
      {
         SocketClient.instance.sendXtMessage(EXTENSION_NAME,param1,param2);
      }
   }
}

