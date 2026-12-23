// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.nnamecard
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.nnamecard.INNameCardService;
   import mmo.interfaces.material.nnamecard.NNameCard;
   import mmo.interfaces.material.nnamecard.UserNNameCard;
   
   public class NNameCardService extends AbstractMaterialService implements INNameCardService
   {
      
      private var _updateMap:Object = null;
      
      private var _hasUpdate:Boolean;
      
      public function NNameCardService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initFossils();
         this.initMyNickNameCard();
      }
      
      private function initFossils() : void
      {
         var _loc4_:Class = null;
         var _loc1_:String = "mmo.materialdata.NNameCardData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         var _loc3_:String = "mmo.materialdata.update.NNameCardData_Update";
         if(ApplicationDomain.currentDomain.hasDefinition(_loc3_))
         {
            _loc4_ = getDefinitionByName(_loc3_) as Class;
            this._updateMap = _loc4_["data"];
         }
         this._hasUpdate = false;
      }
      
      private function initMyNickNameCard() : void
      {
         var _loc4_:Object = null;
         var _loc5_:UserNNameCard = null;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserNNameCard = null;
         var _loc9_:UserNNameCard = null;
         var _loc10_:int = 0;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.NICKNAMECARD) as Array;
         var _loc3_:Dictionary = new Dictionary();
         for each(_loc4_ in _loc2_)
         {
            _loc6_ = int(_loc4_.di);
            if(_loc3_[_loc6_] == null)
            {
               _loc7_ = this.getMaterialById(_loc6_);
               if(_loc7_ == null)
               {
                  throw new Error("没有 " + _loc6_);
               }
               _loc8_ = new UserNNameCard(_loc7_,1,0);
               _loc3_[_loc6_] = _loc8_;
            }
            else
            {
               _loc9_ = _loc3_[_loc6_];
               _loc10_ = _loc9_.quantity + 1;
               _loc9_.setQuantity(_loc10_);
            }
         }
         for each(_loc5_ in _loc3_)
         {
            this.addMyMaterial(_loc5_);
         }
         this.onInited();
      }
      
      override public function getMaterialById(param1:int) : Material
      {
         if(this._updateMap != null && this._updateMap[param1] != null)
         {
            return this._updateMap[param1];
         }
         return this.materialsMap[param1];
      }
      
      override public function getMaterialsMap() : Object
      {
         if(!this._hasUpdate)
         {
            this.updateMaterialMap();
         }
         return this.materialsMap;
      }
      
      private function updateMaterialMap() : void
      {
         var _loc1_:NNameCard = null;
         if(this._updateMap == null)
         {
            return;
         }
         for each(_loc1_ in this._updateMap)
         {
            this.materialsMap[_loc1_.id] = _loc1_;
         }
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.FOSSIL;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserNNameCard(_loc4_,param2,param3);
      }
      
      public function getNickNameCardById(param1:int) : NNameCard
      {
         return this.getMaterialById(param1) as NNameCard;
      }
      
      public function getMyNickNameCardById(param1:int) : UserNNameCard
      {
         return this.getMyMaterialById(param1) as UserNNameCard;
      }
      
      public function getNNameCardViewById(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         return this.getView(param1,param2,param3,param4,param5);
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
         var viewCreator:NNameCardCreator = new NNameCardCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:NNameCardCreator = new NNameCardCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      public function getMyFossilQuantityById(param1:int) : int
      {
         var _loc2_:UserNNameCard = this.getMyNickNameCardById(param1);
         if(_loc2_ == null)
         {
            return 0;
         }
         return _loc2_.quantity;
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var container:Sprite = param1;
         var materialId:int = param2;
         var domain:ApplicationDomain = param3;
         var extraParams:Object = param4;
         var viewCreator:NNameCardCreator = new NNameCardCreator();
         viewCreator.setView(container,materialId,function(param1:MaterialViewContainer):void
         {
            var _loc2_:Rectangle = param1.getBounds(container);
            var _loc3_:Rectangle = DisplayUtil.getVisibleBounds(param1);
            param1.scaleX = param1.scaleY = Math.min(ICON_STANDARD_SIZE / _loc3_.width,ICON_STANDARD_SIZE / _loc3_.height);
            param1.x = ICON_STANDARD_SIZE / 2 - (_loc3_.width / 2 + _loc2_.x + _loc3_.x) * param1.scaleX;
            param1.y = ICON_STANDARD_SIZE / 2 - (_loc3_.height / 2 + _loc2_.y + _loc3_.y) * param1.scaleY;
         },this,domain);
      }
   }
}

