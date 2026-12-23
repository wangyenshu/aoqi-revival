// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar
{
   import mmo.framework.comm.SocketClient;
   
   public class AvatarClient
   {
      
      private static var _instance:AvatarClient;
      
      private static const EXTENSIONS_NAME:String = "MaterialExtension";
      
      public function AvatarClient()
      {
         super();
      }
      
      internal static function getInstance() : AvatarClient
      {
         if(_instance == null)
         {
            _instance = new AvatarClient();
         }
         return _instance;
      }
      
      public function setAddtionalClothes(param1:String) : void
      {
         this.sendXtMessage(AvatarService.UPDATE_ADDITIONAL_CLOTHES,{"ac":param1});
      }
      
      public function setRidePetAddtionalClothes(param1:String, param2:int) : void
      {
         this.sendXtMessage(AvatarService.UPDATE_ADDITIONAL_CLOTHES,{
            "ac":param1,
            "pmId":param2
         });
      }
      
      public function clearAddtionalClothes(param1:String) : void
      {
         this.sendXtMessage(AvatarService.UPDATE_ADDITIONAL_CLOTHES,{"ac":param1});
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(EXTENSIONS_NAME,param1,param2);
      }
   }
}

