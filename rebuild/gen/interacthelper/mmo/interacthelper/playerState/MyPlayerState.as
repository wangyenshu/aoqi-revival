// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.playerState
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.disable.DisableType;
   import mmo.interfaces.disable.IDisableService;
   import mmo.interfaces.fly.IFlyService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.interfaces.robot.data.IRobotDataService;
   
   public class MyPlayerState
   {
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var _robotData:IRobotDataService = ServiceContainer.getService(IRobotDataService);
      
      private var _petDataService:IPetDataService = ServiceContainer.getService(IPetDataService);
      
      private var _ridePetService:IRideService = ServiceContainer.getService(IRideService);
      
      private var disableService:IDisableService;
      
      private var _isRobotFollowing:Boolean;
      
      private var _followingPetId:int;
      
      private var _ridingPetId:int;
      
      private var isCanceledState:Boolean;
      
      public function MyPlayerState()
      {
         super();
         this.isCanceledState = false;
      }
      
      public function cancelMyPlayerState() : void
      {
         if(this.isCanceledState)
         {
            return;
         }
         this.isCanceledState = true;
         if(this.disableService != null)
         {
            this.cancelMyPlayerStateHandle();
         }
         ServiceContainer.instance.tryGetService(IDisableService,function(param1:IDisableService, param2:Object):void
         {
            disableService = param1;
            cancelMyPlayerStateHandle();
         });
      }
      
      public function recoverMyPlayerState() : void
      {
         if(!this.isCanceledState)
         {
            return;
         }
         this.isCanceledState = false;
         if(this.disableService != null)
         {
            this.recoverMyPlayerStateHandle();
         }
         ServiceContainer.instance.tryGetService(IDisableService,function(param1:IDisableService, param2:Object):void
         {
            disableService = param1;
            recoverMyPlayerStateHandle();
         });
      }
      
      private function cancelMyPlayerStateHandle() : void
      {
         this._followingPetId = this._petDataService.getCurFollowPetId();
         this._ridingPetId = this._ridePetService.ridingPetId;
         this._isRobotFollowing = this._robotData.isRobotFollowing;
         if(this._followingPetId > 0)
         {
            this._petDataService.setPetFollow(0);
         }
         if(this._ridingPetId > 0)
         {
            this._ridePetService.unRide();
         }
         if(this._isRobotFollowing)
         {
            this.disableService.disablePlayerAction(DisableType.ROBOT_FOLLOW);
         }
         var _loc1_:IFlyService = ServiceContainer.getService(IFlyService);
         _loc1_.land(true);
      }
      
      private function recoverMyPlayerStateHandle() : void
      {
         if(this._followingPetId > 0)
         {
            this._petDataService.setPetFollow(this._followingPetId);
         }
         if(this._ridingPetId > 0)
         {
            this._ridePetService.ride(this._ridingPetId);
         }
         if(this._isRobotFollowing)
         {
            this.disableService.recoverPlayerAction(DisableType.ROBOT_FOLLOW);
         }
      }
   }
}

