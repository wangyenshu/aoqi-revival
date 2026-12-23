// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.substitute
{
   import flash.events.EventDispatcher;
   import mmo.common.user.UserInfo;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.PlayerManagerEvent;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.sceneplayer.ScenePlayer;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.socketserver.data.User;
   
   public class SubstituteManager extends EventDispatcher
   {
      
      public static const instance:SubstituteManager = new SubstituteManager();
      
      private const SubstituteKey:String = "Player_SubstituteKey";
      
      private const Avatar_Substitute_Key:String = "avatar_sub";
      
      public function SubstituteManager()
      {
         super();
      }
      
      public function init() : void
      {
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
         PlayerManager.getInstance().addEventListener(PlayerManagerEvent.ENTER_ROOM,this.onUserEnter);
         PlayerManager.getInstance().addEventListener(PlayerManagerEvent.LEAVE_ROOM,this.onUserLeave);
         SocketClient.instance.addEventListener(SocketClientEvent.onUserVariablesUpdate,this.onUserVarChanged);
      }
      
      private function onSceneInited(param1:SceneManagerEvent) : void
      {
         var _loc2_:ScenePlayer = null;
         for each(_loc2_ in PlayerManager.getInstance().playerList)
         {
         }
      }
      
      public function setSubstitute(param1:ScenePlayer, param2:String, param3:Function = null, param4:* = null, param5:Boolean = false, param6:int = 6, param7:Boolean = true) : Boolean
      {
         var rideService:IRideService;
         var myCallbackInfo:Function;
         var substitute:AvatarSubstitute;
         var result:Boolean;
         var player:ScenePlayer = param1;
         var avatar:String = param2;
         var callback:Function = param3;
         var thisObj:* = param4;
         var broadcast:Boolean = param5;
         var priority:int = param6;
         var isUnRide:Boolean = param7;
         if(player.isDisposed)
         {
            return false;
         }
         rideService = ServiceContainer.getService(IRideService);
         if(isUnRide && player.getName() == UserInfo.userName && rideService.ridingPetId > 0)
         {
            rideService.unRide();
         }
         myCallbackInfo = function(param1:IDressily):void
         {
            if(callback != null)
            {
               callback.apply(thisObj,[param1]);
            }
            if(!broadcast)
            {
               dispatchEvent(new SubstituteManagerEvent(SubstituteManagerEvent.onApplyed,player,avatar));
            }
         };
         substitute = this.getPlayerSubstitute(player);
         result = substitute.apply(avatar,myCallbackInfo,thisObj,priority);
         if(result && broadcast)
         {
            SubstituteClient.getInstance().setMyAvatarSubstitute(avatar);
         }
         return result;
      }
      
      public function setSubstituteVisible(param1:ScenePlayer, param2:Boolean) : void
      {
         var _loc3_:AvatarSubstitute = param1.getProperty(this.SubstituteKey) as AvatarSubstitute;
         if(_loc3_ != null)
         {
            _loc3_.visible = param2;
         }
      }
      
      public function isPlayerHasSubsitute(param1:ScenePlayer) : Boolean
      {
         var _loc2_:AvatarSubstitute = param1.getProperty(this.SubstituteKey) as AvatarSubstitute;
         return _loc2_ != null;
      }
      
      public function clearSubstitute(param1:ScenePlayer, param2:Boolean = false, param3:int = 6) : void
      {
         var _loc4_:AvatarSubstitute = this.getPlayerSubstitute(param1);
         if(param3 < _loc4_.getCurPriority())
         {
            return;
         }
         _loc4_.clear(param3);
         _loc4_.dispose();
         param1.setProperty(this.SubstituteKey,null);
         if(param2)
         {
            SubstituteClient.getInstance().clearMyAvatarSubstitute();
         }
         this.dispatchEvent(new SubstituteManagerEvent(SubstituteManagerEvent.onCleared,param1,""));
         if(!param2)
         {
            this.tryShowSubstiturteFromVar(param1);
         }
      }
      
      private function getPlayerSubstitute(param1:ScenePlayer) : AvatarSubstitute
      {
         var _loc2_:AvatarSubstitute = param1.getProperty(this.SubstituteKey) as AvatarSubstitute;
         if(_loc2_ == null)
         {
            _loc2_ = new AvatarSubstitute(param1);
            param1.setProperty(this.SubstituteKey,_loc2_);
         }
         return _loc2_;
      }
      
      private function onUserEnter(param1:PlayerManagerEvent) : void
      {
         var _loc2_:ScenePlayer = param1.player as ScenePlayer;
         this.tryShowSubstiturteFromVar(_loc2_);
      }
      
      private function tryShowSubstiturteFromVar(param1:ScenePlayer) : void
      {
         var _loc2_:User = SocketClient.instance.activeRoom.getUser(param1.getName());
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:String = _loc2_.getVariable(this.Avatar_Substitute_Key);
         if(_loc3_ == null || _loc3_ == "")
         {
            return;
         }
         var _loc4_:AvatarSubstitute = this.getPlayerSubstitute(param1);
         _loc4_.apply(_loc3_);
      }
      
      private function onUserLeave(param1:PlayerManagerEvent) : void
      {
         var _loc2_:ScenePlayer = param1.player as ScenePlayer;
         var _loc3_:AvatarSubstitute = _loc2_.getProperty(this.SubstituteKey) as AvatarSubstitute;
         if(_loc3_ != null)
         {
            _loc3_.dispose();
            _loc2_.setProperty(this.SubstituteKey,null);
         }
      }
      
      private function onUserVarChanged(param1:SocketClientEvent) : void
      {
         var _loc2_:User = param1.params.user;
         if(_loc2_.getName() == UserInfo.userName)
         {
            return;
         }
         var _loc3_:Array = param1.params.changedVars;
         if(!_loc3_.hasOwnProperty(this.Avatar_Substitute_Key))
         {
            return;
         }
         var _loc4_:ScenePlayer = PlayerManager.getInstance().playerList[_loc2_.getName()];
         if(_loc4_ == null || _loc4_.isDisposed)
         {
            return;
         }
         var _loc5_:AvatarSubstitute = this.getPlayerSubstitute(_loc4_);
         var _loc6_:String = _loc2_.getVariable(this.Avatar_Substitute_Key);
         if(_loc6_ == null || _loc6_ == "")
         {
            _loc5_.clear();
         }
         else
         {
            _loc5_.apply(_loc6_);
            this.dispatchEvent(new SubstituteManagerEvent(SubstituteManagerEvent.onApplyed,_loc4_,_loc6_));
         }
      }
   }
}

