// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache
{
   import mmo.common.event.EnterFrameManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.loader.scheduler.ResPriority;
   
   public class RidePetResourceCacher
   {
      
      private var _ridePetResourceMap:Object = {};
      
      private var _loadingQueue:Vector.<RidePetResource> = new Vector.<RidePetResource>();
      
      private var _loadingRidePetResesource:RidePetResource;
      
      private var _rideService:IRideService;
      
      public function RidePetResourceCacher()
      {
         super();
      }
      
      private function get rideService() : IRideService
      {
         if(Boolean(this._rideService))
         {
            return this._rideService;
         }
         this._rideService = ServiceContainer.getService(IRideService);
         return this._rideService;
      }
      
      public function cachePet(param1:int, param2:FunCallInfo) : void
      {
         var _loc3_:RidePetResource = this._ridePetResourceMap[param1];
         if(_loc3_ == null || _loc3_.isDisposed)
         {
            this.createRidePetResource(param1,param2);
            return;
         }
         if(_loc3_.isCached)
         {
            param2.apply([_loc3_]);
            return;
         }
         _loc3_.pushCachedCallback(param2);
      }
      
      private function createRidePetResource(param1:int, param2:FunCallInfo) : void
      {
         var _loc3_:RidePetResource = null;
         if(this.isMyPet(param1))
         {
            _loc3_ = new RidePetResource(param1,ResPriority.HIGHEST);
            this._loadingQueue.unshift(_loc3_);
         }
         else
         {
            _loc3_ = new RidePetResource(param1,ResPriority.LOWEST);
            this._loadingQueue.push(_loc3_);
         }
         _loc3_.pushCachedCallback(param2);
         this._ridePetResourceMap[param1] = _loc3_;
         this.tryLoadResource();
      }
      
      private function isMyPet(param1:int) : Boolean
      {
         if(this.rideService.ridingPetId == param1)
         {
            return true;
         }
         return false;
      }
      
      private function tryLoadResource() : void
      {
         if(Boolean(this._loadingRidePetResesource))
         {
            return;
         }
         if(this._loadingQueue.length == 0)
         {
            return;
         }
         this._loadingRidePetResesource = this._loadingQueue.shift();
         this._loadingRidePetResesource.loadResource(new FunCallInfo(this.onLoadedPetResource));
      }
      
      private function onLoadedPetResource() : void
      {
         this._loadingRidePetResesource = null;
         EnterFrameManager.instance.registerNextFrame(this.tryLoadResource);
      }
   }
}

