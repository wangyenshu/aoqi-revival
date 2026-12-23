// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class RecommendClient
   {
      
      private static var _instance:RecommendClient;
      
      private static const EXTENSION_NAME:String = "RecommendExtension";
      
      public static const cmdGetRecommendFriend:String = "99_1";
      
      public function RecommendClient()
      {
         super();
      }
      
      public static function get instance() : RecommendClient
      {
         if(_instance == null)
         {
            _instance = new RecommendClient();
         }
         return _instance;
      }
      
      public function getRecommendFriend(param1:int) : void
      {
         this.sendXtMessage(cmdGetRecommendFriend,{"n":param1});
      }
      
      private function sendXtMessage(param1:String, param2:Object = null) : *
      {
         SocketClient.instance.sendXtMessage(EXTENSION_NAME,param1,param2);
      }
   }
}

