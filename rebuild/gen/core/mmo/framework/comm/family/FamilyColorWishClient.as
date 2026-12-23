// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm.family
{
   import mmo.framework.comm.SocketClient;
   
   public class FamilyColorWishClient
   {
      
      private static var _instance:FamilyColorWishClient;
      
      private static var _extensionName:String = "FamilyExtension";
      
      public static var cmdGetColorWishInfo:String = "7_8_1";
      
      public static var cmdInputEnergy:* = "7_8_2";
      
      public static var cmdIncreaseDamage:* = "7_8_3";
      
      public static var cmdIncreaseTime:* = "7_8_4";
      
      public static var cmdOpenWish:* = "7_8_5";
      
      public static var onWishOpen:* = "7_8_100";
      
      public function FamilyColorWishClient()
      {
         super();
      }
      
      public static function get instance() : FamilyColorWishClient
      {
         if(_instance == null)
         {
            _instance = new FamilyColorWishClient();
         }
         return _instance;
      }
      
      public function getColorWishInfo(param1:int) : void
      {
         this.sendXtMessage(cmdGetColorWishInfo,{"f":param1});
      }
      
      public function inputEnergy(param1:int, param2:int) : void
      {
         this.sendXtMessage(cmdInputEnergy,{
            "t":param1,
            "ci":param2
         });
      }
      
      public function increaseDamage(param1:int) : void
      {
         this.sendXtMessage(cmdIncreaseDamage,{"n":param1});
      }
      
      public function increaseTime(param1:int) : void
      {
         this.sendXtMessage(cmdIncreaseTime,{"n":param1});
      }
      
      public function openWish() : void
      {
         this.sendXtMessage(cmdOpenWish);
      }
      
      private function sendXtMessage(param1:String, param2:Object = null) : *
      {
         SocketClient.instance.sendXtMessage(_extensionName,param1,param2);
      }
   }
}

