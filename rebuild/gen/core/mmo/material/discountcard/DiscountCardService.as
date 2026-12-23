// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.discountcard
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.discountcard.IDiscountCardService;
   import mmo.interfaces.material.discountcard.UserDiscountCard;
   
   public class DiscountCardService extends AbstractMaterialService implements IDiscountCardService
   {
      
      public function DiscountCardService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initDiscountCard();
         this.initMyDiscountCard();
      }
      
      private function initDiscountCard() : void
      {
         var _loc1_:String = "mmo.materialdata.DiscountCardData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
      }
      
      private function initMyDiscountCard() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Material = null;
         var _loc9_:UserDiscountCard = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.DISCOUNT_CARD) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = int(_loc3_.rcid);
            _loc7_ = int(_loc3_.od);
            _loc8_ = this.getMaterialById(_loc6_);
            if(_loc8_ == null)
            {
               throw new Error("没有 " + _loc6_);
            }
            _loc9_ = new UserDiscountCard(_loc4_,_loc8_,_loc5_,_loc7_);
            this.addMyMaterial(_loc9_);
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.DISCOUNT_CARD;
      }
      
      public function getNewDiscountCard(param1:int, param2:int, param3:int, param4:int) : UserMaterial
      {
         var _loc5_:Material = this.getMaterialById(param2);
         if(_loc5_ == null)
         {
            throw new Error("invalidate material id:" + param2);
         }
         return new UserDiscountCard(param1,_loc5_,param3,param4);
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
         var viewCreator:DiscountCardViewCreator = new DiscountCardViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:DiscountCardViewCreator = new DiscountCardViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:DiscountCardViewCreator = new DiscountCardViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

