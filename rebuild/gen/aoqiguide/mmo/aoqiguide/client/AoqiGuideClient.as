// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.client
{
   import mmo.framework.comm.SocketClient;
   
   public class AoqiGuideClient
   {
      
      private static var _instance:AoqiGuideClient;
      
      private static const EXTENSION_NAME:String = "UserDisplayExtension";
      
      public static const onGetUpdateMaxBattleEffectiveness:String = "17_10";
      
      public static const cmdGetMaxBattleEffectiveness:String = "17_9";
      
      public function AoqiGuideClient()
      {
         super();
      }
      
      public static function get instance() : AoqiGuideClient
      {
         if(_instance == null)
         {
            _instance = new AoqiGuideClient();
         }
         return _instance;
      }
      
      public function getMaxBattlePower() : void
      {
         this.sendXtMessage(cmdGetMaxBattleEffectiveness,{});
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(EXTENSION_NAME,param1,param2);
      }
   }
}

