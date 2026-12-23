// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player
{
   import flash.utils.Dictionary;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.framework.comm.data.UserPoint;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.team.ITeamService;
   import mmo.play.player.movable.IMovable;
   import mmo.socketserver.data.User;
   
   public class PlayerMovementController
   {
      
      private var _movableList:Dictionary;
      
      public function PlayerMovementController()
      {
         super();
         this._movableList = new Dictionary();
         SocketClient.instance.addEventListener(SocketClientEvent.onUserMove,this.onUserMove);
         SocketClient.instance.addEventListener(SocketClientEvent.onUserJump,this.onUserJump);
      }
      
      public function registerMovable(param1:String, param2:IMovable) : void
      {
         this._movableList[param1] = param2;
      }
      
      public function removeMovable(param1:String) : void
      {
         this._movableList[param1] = null;
         delete this._movableList[param1];
      }
      
      public function clear() : void
      {
         this._movableList = new Dictionary();
      }
      
      public function dispose() : void
      {
         SocketClient.instance.removeEventListener(SocketClientEvent.onUserMove,this.onUserMove);
         SocketClient.instance.removeEventListener(SocketClientEvent.onUserJump,this.onUserJump);
      }
      
      private function onUserMove(param1:SocketClientEvent) : void
      {
         var _loc5_:UserPoint = null;
         var _loc2_:User = param1.params.user as User;
         var _loc3_:IMovable = this._movableList[_loc2_.getName()] as IMovable;
         var _loc4_:ITeamService = ServiceContainer.getService(ITeamService);
         if(_loc4_.getMyTeam() != null && Boolean(_loc4_.isLeader()) && Boolean(_loc4_.getMyTeam().isTeamMember(_loc2_.getName())))
         {
            return;
         }
         if(_loc3_ != null)
         {
            _loc5_ = param1.params.point;
            _loc3_.moveTo(_loc5_.x,_loc5_.y);
         }
      }
      
      private function onUserJump(param1:SocketClientEvent) : void
      {
         var _loc5_:UserPoint = null;
         var _loc2_:User = param1.params.user as User;
         var _loc3_:IMovable = this._movableList[_loc2_.getName()] as IMovable;
         var _loc4_:ITeamService = ServiceContainer.getService(ITeamService);
         if(_loc4_.getMyTeam() != null && Boolean(_loc4_.isLeader()) && Boolean(_loc4_.getMyTeam().isTeamMember(_loc2_.getName())))
         {
            return;
         }
         if(_loc3_ != null)
         {
            _loc5_ = param1.params.point;
            _loc3_.jumpTo(_loc5_.x,_loc5_.y);
         }
      }
   }
}

