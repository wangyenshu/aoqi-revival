// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.substitute
{
   import mmo.framework.comm.SocketClient;
   
   public class SubstituteClient
   {
      
      private static var _instance:SubstituteClient;
      
      private static const extName:String = "MaterialExtension";
      
      public static const onSetMyAvatarSubstitute:* = "3_0_5";
      
      public static const onClearMyAvatarSubstitute:* = "3_0_6";
      
      public function SubstituteClient()
      {
         super();
      }
      
      public static function getInstance() : SubstituteClient
      {
         if(_instance == null)
         {
            _instance = new SubstituteClient();
         }
         return _instance;
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(extName,param1,param2);
      }
      
      public function setMyAvatarSubstitute(param1:String) : *
      {
         this.sendXtMessage(onSetMyAvatarSubstitute,{"avatar":param1});
      }
      
      public function clearMyAvatarSubstitute() : *
      {
         this.sendXtMessage(onClearMyAvatarSubstitute,{});
      }
   }
}

