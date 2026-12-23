// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   import flash.events.EventDispatcher;
   
   public class GatherClient extends EventDispatcher
   {
      
      private static var _instance:GatherClient;
      
      private static var extensionName:* = "MaterialExtension";
      
      public static const cmdGetGatherInfo:* = "3_4_0";
      
      public static const cmdStartGather:* = "3_4_1";
      
      public static const cmdEndGather:* = "3_4_2";
      
      public function GatherClient()
      {
         super();
      }
      
      public static function get instance() : GatherClient
      {
         if(_instance == null)
         {
            _instance = new GatherClient();
         }
         return _instance;
      }
      
      private function sendXtMessage(param1:String, param2:Object) : *
      {
         SocketClient.instance.sendXtMessage(extensionName,param1,param2);
      }
      
      public function getGatherInfo() : void
      {
         this.sendXtMessage(cmdGetGatherInfo,{});
      }
      
      public function startGather() : void
      {
      }
      
      public function endGather(param1:int, param2:int = 0) : void
      {
         this.sendXtMessage(cmdEndGather,{
            "id":param1,
            "c":param2
         });
      }
   }
}

