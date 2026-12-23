// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class CommentClient
   {
      
      private static var _instance:CommentClient;
      
      private static const EXTENSION_NAME:String = "CommentExtension";
      
      public static const cmdSumbit:String = "103_1";
      
      public function CommentClient()
      {
         super();
      }
      
      public static function get instance() : CommentClient
      {
         if(_instance == null)
         {
            _instance = new CommentClient();
         }
         return _instance;
      }
      
      public function sumbit(param1:int, param2:String) : void
      {
         this.sendXtMessage(cmdSumbit,{
            "ti":param1,
            "ct":param2
         });
      }
      
      private function sendXtMessage(param1:String, param2:Object = null) : *
      {
         SocketClient.instance.sendXtMessage(EXTENSION_NAME,param1,param2);
      }
   }
}

