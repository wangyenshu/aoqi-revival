// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player
{
   import flash.utils.Dictionary;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.play.player.dressily.IDressily;
   import mmo.socketserver.data.User;
   
   public class PlayerAvaterController
   {
      
      private var _dressilyList:Dictionary;
      
      public function PlayerAvaterController()
      {
         super();
         this._dressilyList = new Dictionary();
         SocketClient.instance.addEventListener(SocketClientEvent.onUserAvatarChange,this.onUserAvatarChange);
         SocketClient.instance.addEventListener(SocketClientEvent.onAction,this.onAction);
      }
      
      public function registerDressily(param1:String, param2:IDressily) : void
      {
         this._dressilyList[param1] = param2;
      }
      
      public function removeDressily(param1:String) : void
      {
         this._dressilyList[param1] = null;
         delete this._dressilyList[param1];
      }
      
      public function clear() : void
      {
         this._dressilyList = new Dictionary();
      }
      
      public function dispose() : void
      {
         SocketClient.instance.removeEventListener(SocketClientEvent.onUserAvatarChange,this.onUserAvatarChange);
         SocketClient.instance.removeEventListener(SocketClientEvent.onAction,this.onAction);
      }
      
      private function onUserAvatarChange(param1:SocketClientEvent) : void
      {
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:IClothesService = null;
         var _loc2_:User = param1.params.user as User;
         var _loc3_:IDressily = this._dressilyList[_loc2_.getName()] as IDressily;
         if(_loc3_ != null)
         {
            _loc4_ = _loc2_.getVariable("c") as String;
            _loc5_ = _loc2_.getVariable("avatar") as String;
            _loc6_ = ServiceContainer.getService(IClothesService) as IClothesService;
            _loc3_.setAvatar(_loc5_);
         }
      }
      
      private function onAction(param1:SocketClientEvent) : void
      {
         var _loc2_:User = param1.params.sender as User;
         if(_loc2_.getId() == SocketClient.instance.myUserId)
         {
            return;
         }
         var _loc3_:String = param1.params.action;
         var _loc4_:IDressily = this._dressilyList[_loc2_.getName()] as IDressily;
         if(_loc4_ != null)
         {
            _loc4_.action(_loc3_);
         }
      }
   }
}

