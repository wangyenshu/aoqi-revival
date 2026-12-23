// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride
{
   import mmo.common.event.EnterFrameManager;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.play.ride.cache.RidePetResourceCacher;
   import mmo.play.scene.SceneManager;
   
   public class RidePetManager
   {
      
      private static var _instance:RidePetManager;
      
      private var _petResourceCacher:RidePetResourceCacher;
      
      private var _ridePetList:Vector.<RidePet> = new Vector.<RidePet>();
      
      public function RidePetManager()
      {
         super();
         this._petResourceCacher = new RidePetResourceCacher();
         EnterFrameManager.instance.registerFun(this.onFrame,null,1);
      }
      
      public static function get instance() : RidePetManager
      {
         if(Boolean(_instance))
         {
            return _instance;
         }
         _instance = new RidePetManager();
         return _instance;
      }
      
      public function getRidePet(param1:int, param2:FunCallInfo) : void
      {
         var _loc3_:RidePetCreateParams = new RidePetCreateParams(param1,param2);
         this._petResourceCacher.cachePet(param1,new FunCallInfo(_loc3_.onGetPetResource));
      }
      
      private function onFrame() : void
      {
         var _loc1_:RidePet = null;
         if(SceneManager.getInstance().isSuspend)
         {
            return;
         }
         for each(_loc1_ in this._ridePetList)
         {
            _loc1_.update();
         }
      }
      
      internal function addRidePet(param1:RidePet) : void
      {
         this._ridePetList.push(param1);
      }
      
      internal function removieRidePet(param1:RidePet) : void
      {
         var _loc2_:int = this._ridePetList.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._ridePetList.splice(_loc2_,1);
         }
      }
   }
}

