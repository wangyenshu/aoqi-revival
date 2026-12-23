// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class AntiAddictinClient
   {
      
      private static var _instance:AntiAddictinClient;
      
      private static var extensionName:String = "AntiAddictionExtension";
      
      public static const cmdAntiShiftGear:String = "55_2";
      
      public static const cmdLogin:String = "55_1";
      
      public static const cmdGetAvailableTime:String = "getAvlTime";
      
      public static const cmdGetCurrentTime:String = "55_4";
      
      public static const cmdSetUnableTalk:String = "55_5";
      
      public static const cmdStopAvailableTime:String = "55_6";
      
      public static const cmdStartAvailableTime:String = "55_7";
      
      public function AntiAddictinClient()
      {
         super();
      }
      
      public static function get instance() : AntiAddictinClient
      {
         if(_instance == null)
         {
            _instance = new AntiAddictinClient();
         }
         return _instance;
      }
      
      public function login() : void
      {
         var _loc1_:Object = {};
         this.sendXtMessage(cmdLogin,_loc1_);
      }
      
      public function getCurrentTime() : void
      {
         var _loc1_:Object = {};
         this.sendXtMessage(cmdGetCurrentTime,_loc1_);
      }
      
      public function sendClientAvailableTime(param1:int) : void
      {
         var _loc2_:Object = {"time":param1};
         this.sendXtMessage(cmdAntiShiftGear,_loc2_);
      }
      
      public function sendUserUnableTalk() : void
      {
         var _loc1_:Object = {};
         this.sendXtMessage(cmdSetUnableTalk,_loc1_);
      }
      
      public function stopAvailableTime() : void
      {
         this.sendXtMessage(cmdStopAvailableTime,null);
      }
      
      public function startAvailableTime() : void
      {
         this.sendXtMessage(cmdStartAvailableTime,null);
      }
      
      private function sendXtMessage(param1:String, param2:Object) : *
      {
         SocketClient.instance.sendXtMessage(extensionName,param1,param2);
      }
   }
}

