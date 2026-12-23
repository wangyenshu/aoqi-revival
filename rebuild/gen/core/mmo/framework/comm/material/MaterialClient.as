// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm.material
{
   import mmo.framework.comm.SocketClient;
   
   public class MaterialClient
   {
      
      private static var _instance:MaterialClient;
      
      public static const cmdDuiHuan:String = "3_3_5";
      
      public static const cmdGetDuiHuanCount:String = "3_3_6";
      
      public static const cmdGetDuiHuanRemianCount:String = "3_3_7";
      
      public function MaterialClient()
      {
         super();
      }
      
      public static function getInstance() : MaterialClient
      {
         if(_instance == null)
         {
            _instance = new MaterialClient();
         }
         return _instance;
      }
      
      public function exchange(param1:int, param2:int, param3:int = 1) : void
      {
         this.sendXtMessage(cmdDuiHuan,{
            "fi":param1,
            "ci":param2,
            "n":param3
         });
      }
      
      public function getExchangeCount(param1:Array) : void
      {
         this.sendXtMessage(cmdGetDuiHuanCount,{"fi":param1});
      }
      
      public function getExchangeRemianCount(param1:Array) : void
      {
         this.sendXtMessage(cmdGetDuiHuanRemianCount,{"fi":param1});
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage("MaterialExtension",param1,param2);
      }
   }
}

