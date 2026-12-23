// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class FamilyExchangeClient
   {
      
      private static var instance:FamilyExchangeClient;
      
      private static const EXTENSION_NAME:String = "FamilyExtension";
      
      public static const cmdExchange:String = "7_0_B";
      
      public function FamilyExchangeClient()
      {
         super();
      }
      
      public static function getInstance() : FamilyExchangeClient
      {
         if(instance == null)
         {
            instance = new FamilyExchangeClient();
         }
         return instance;
      }
      
      public function exchange(param1:int, param2:int, param3:int) : void
      {
         this.sendXtMessage(cmdExchange,{
            "f":param1,
            "n":param2,
            "c":param3
         });
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(EXTENSION_NAME,param1,param2);
      }
   }
}

