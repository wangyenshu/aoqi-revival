// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class MoneyClient
   {
      
      private static var _instance:*;
      
      public static const EXT_NAME:String = "MoneyExtension";
      
      public static const cmdExchangeAoBi:String = "56_1";
      
      public static const cmdGetConsumeLog:String = "56_2";
      
      public function MoneyClient()
      {
         super();
      }
      
      public static function get instance() : MoneyClient
      {
         if(null == _instance)
         {
            _instance = new MoneyClient();
         }
         return _instance;
      }
      
      public function exchangeAobi(param1:int, param2:int, param3:Boolean = false) : void
      {
         this.sendXtMessage(cmdExchangeAoBi,{
            "a":param1,
            "c":param2,
            "yp":param3
         });
      }
      
      public function getConsumeLog(param1:int, param2:int) : void
      {
         this.sendXtMessage(cmdGetConsumeLog,{
            "o":param1,
            "l":param2
         });
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(EXT_NAME,param1,param2);
      }
   }
}

