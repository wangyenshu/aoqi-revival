// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.pack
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
   import mmo.interfaces.material.pack.IPackService;
   import mmo.interfaces.material.pack.Pack;
   import mmo.interfaces.material.pack.UserPack;
   
   public class PackService extends AbstractMaterialService implements IPackService
   {
      
      private var _updateMap:Object = null;
      
      private var _hasUpdate:Boolean;
      
      public function PackService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initItems();
         this.initMyItems();
      }
      
      private function initItems() : void
      {
         var _loc4_:Class = null;
         var _loc1_:String = "mmo.materialdata.PackData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         this._hasUpdate = false;
         var _loc3_:String = "mmo.materialdata.update.PackData_Update";
         if(ApplicationDomain.currentDomain.hasDefinition(_loc3_))
         {
            _loc4_ = getDefinitionByName(_loc3_) as Class;
            this._updateMap = _loc4_["data"];
         }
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
         var _loc1_:Pack = null;
         if(this._updateMap == null)
         {
            return;
         }
         for each(_loc1_ in this._updateMap)
         {
            this.materialsMap[_loc1_.id] = _loc1_;
         }
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserPack = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.TYPE_PACK) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = int(_loc3_.uq);
            _loc7_ = this.getMaterialById(_loc4_);
            if(_loc7_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc8_ = new UserPack(_loc7_,_loc5_,_loc6_);
            this.addMyMaterial(_loc8_);
         }
         this.onInited();
      }
      
      public function getPackById(param1:int) : Pack
      {
         return this.getMaterialById(param1) as Pack;
      }
      
      public function getMyPackById(param1:int) : UserPack
      {
         return this.getMyMaterialById(param1) as UserPack;
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.TYPE_PACK;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserPack(_loc4_,param2,param3);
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
         var viewCreator:PackViewCreator = new PackViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:PackViewCreator = new PackViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:PackViewCreator = new PackViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

