// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.legend
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.legend.ILegendItemDefine;
   import mmo.interfaces.legend.ILegendService;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.legend.ILegendItemService;
   import mmo.material.ViewCreatorBase;
   
   public class LegendItemService extends AbstractMaterialService implements ILegendItemService
   {
      
      private static const MATERIAL_TYPE:int = MaterialTypes.LEGEND_ITEM;
      
      private static const VIEW_URL_PEFFIX:String = "legend/items/item";
      
      private static const VIEW_CLS_PEFFIX:String = "mmo.legend.items.Item";
      
      public function LegendItemService()
      {
         super();
      }
      
      private static function getViewCreator() : ViewCreatorBase
      {
         var _loc1_:ViewCreatorBase = new ViewCreatorBase(MATERIAL_TYPE);
         _loc1_.autoMoveWaitMc = false;
         _loc1_.viewPrefix = VIEW_CLS_PEFFIX;
         _loc1_.viewUrl = VIEW_URL_PEFFIX;
         return _loc1_;
      }
      
      private static function getMaterial(param1:int, param2:String, param3:String) : Material
      {
         return new Material(param1,MATERIAL_TYPE,param2,0,0,false,999999,false,999999,param3);
      }
      
      override public function get materialType() : int
      {
         return MATERIAL_TYPE;
      }
      
      override public function init() : void
      {
         var _loc2_:ILegendItemDefine = null;
         var _loc3_:IGetMaterialDataService = null;
         var _loc4_:Object = null;
         var _loc1_:ILegendService = ServiceContainer.getService(ILegendService);
         for each(_loc2_ in _loc1_.getItemDefinesAll())
         {
            this.materialsMap[String(_loc2_.id)] = getMaterial(_loc2_.id,_loc2_.name,_loc2_.desc);
         }
         _loc3_ = ServiceContainer.getService(IGetMaterialDataService);
         for each(_loc4_ in _loc3_.getMaterialData(MATERIAL_TYPE))
         {
            addMyMaterial(this.getNewUserMaterial(_loc4_["i"],_loc4_["n"],_loc4_["uq"]));
         }
         onInited();
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("Invalidate material id: " + param1);
         }
         return new UserMaterial(_loc4_,MATERIAL_TYPE,param2,param3);
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var self:LegendItemService = null;
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         self = this;
         var onGetView:Function = function(param1:MaterialViewContainer):*
         {
            self.onGetView(materialId,param1);
         };
         var viewCreator:ViewCreatorBase = getViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:ViewCreatorBase = getViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var container:Sprite = param1;
         var materialId:int = param2;
         var domain:ApplicationDomain = param3;
         var extraParams:Object = param4;
         var creator:ViewCreatorBase = getViewCreator();
         creator.setView(container,materialId,function(param1:MaterialViewContainer):void
         {
            var _loc2_:Number = Math.max(param1.width,param1.height);
            param1.scaleX = param1.scaleY = ICON_STANDARD_SIZE / _loc2_;
            param1.x = ICON_STANDARD_SIZE / 2;
            param1.y = ICON_STANDARD_SIZE / 2;
         },this,domain);
      }
   }
}

