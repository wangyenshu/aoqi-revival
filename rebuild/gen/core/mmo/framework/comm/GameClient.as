// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class GameClient
   {
      
      private static var _instance:*;
      
      public static const CMD_START_GAME_GATE:String = "18_0";
      
      public static const CMD_FINISH_GAME:String = "18_3";
      
      public static const CMD_GetMaxGate:String = "18_4";
      
      public static const CMD_GetGameInfos:String = "18_5";
      
      public static const CMD_GetWeeklyRankInfo:String = "18_10";
      
      public static const EXT_NAME:String = "SmallGameExtension";
      
      public function GameClient()
      {
         super();
      }
      
      public static function get instance() : GameClient
      {
         if(null == _instance)
         {
            _instance = new GameClient();
         }
         return _instance;
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(EXT_NAME,param1,param2);
      }
      
      public function sendStartGameGateMsg(param1:int, param2:Boolean = true) : void
      {
         this.sendXtMessage(CMD_START_GAME_GATE,{
            "gid":param1,
            "jr":param2
         });
      }
      
      public function sendFinishGameMsg(param1:int, param2:int, param3:int = 0, param4:Array = null, param5:Boolean = true) : void
      {
         this.sendXtMessage(CMD_FINISH_GAME,{
            "s":param1,
            "g":param2,
            "c":param3,
            "x":param4,
            "jr":param5
         });
      }
      
      public function getGameInfos() : void
      {
         this.sendXtMessage(CMD_GetGameInfos,{});
      }
      
      public function sendGetMaxGate(param1:int) : void
      {
         this.sendXtMessage(CMD_GetMaxGate,{"gi":param1});
      }
      
      public function getWeeklyRankInfo(param1:int) : void
      {
         this.sendXtMessage(CMD_GetWeeklyRankInfo,{"gi":param1});
      }
   }
}

