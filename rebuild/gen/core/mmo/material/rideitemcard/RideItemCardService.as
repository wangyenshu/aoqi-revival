// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.rideitemcard
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.rideitemcard.IRideItemCardService;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.interfaces.pet.ride.IRideServiceV2;
   
   public class RideItemCardService extends AbstractMaterialService implements IRideItemCardService
   {
      
      private static const PREFIX_URL:String = "rideitemcard/itemcard";
      
      private static const PREFIX_CLS:String = "mmo.rideitemcard.RideItemCard";
      
      public function RideItemCardService()
      {
         super();
      }
      
      override public function init() : void
      {
         var _loc2_:Material = null;
         var _loc1_:IRideServiceV2 = ServiceContainer.getService(IRideService);
         for each(_loc2_ in _loc1_.getAllItemCardDefine())
         {
            this.materialsMap[String(_loc2_.id)] = _loc2_;
         }
         onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.RIDE_ITEM_CARD;
      }
      
      override public function getMaterialById(param1:int) : Material
      {
         var _loc2_:IRideServiceV2 = ServiceContainer.getService(IRideService);
         return _loc2_.getItemCardMaterialById(param1);
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("Invalidate material id: " + param1);
         }
         return new UserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):*
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:RideItemCardViewCreator = this.getViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      private function getViewCreator() : RideItemCardViewCreator
      {
         var _loc1_:RideItemCardViewCreator = new RideItemCardViewCreator();
         _loc1_.viewPrefix = PREFIX_CLS;
         _loc1_.viewUrl = PREFIX_URL;
         return _loc1_;
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:RideItemCardViewCreator = this.getViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

