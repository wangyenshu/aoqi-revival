// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.item
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialUseEvent;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.material.item.Item;
   import mmo.interfaces.material.item.UserItem;
   import mmo.material.client.MaterialClient;
   
   public class ItemService extends AbstractMaterialService implements IItemService
   {
      
      private var _updateMap:Object = null;
      
      private var _hasUpdate:Boolean;
      
      public function ItemService()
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
         var _loc1_:String = "mmo.materialdata.ItemData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         var _loc3_:String = "mmo.materialdata.update.ItemData_Update";
         if(ApplicationDomain.currentDomain.hasDefinition(_loc3_))
         {
            _loc4_ = getDefinitionByName(_loc3_) as Class;
            this._updateMap = _loc4_["data"];
         }
         this._hasUpdate = false;
         this.materialsMap = _loc2_["data"];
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
         var _loc1_:Item = null;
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
         var _loc8_:UserItem = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.ITEM) as Array;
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
            _loc8_ = new UserItem(_loc7_,_loc5_,_loc6_);
            this.addMyMaterial(_loc8_);
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.ITEM;
      }
      
      override public function getEffectiveDayById(param1:int) : Object
      {
         var _loc2_:Object = null;
         for each(_loc2_ in daysMap)
         {
            if(_loc2_.id == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserItem(_loc4_,param2,param3);
      }
      
      public function getItemById(param1:int) : Item
      {
         return this.getMaterialById(param1) as Item;
      }
      
      public function getMyItemById(param1:int) : UserItem
      {
         return this.getMyMaterialById(param1) as UserItem;
      }
      
      public function getItemViewById(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         return this.getView(param1,param2,param3,param4,param5);
      }
      
      public function getMyItemsByType(param1:int) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:Array = this.getMyMaterials();
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            if(Item(UserItem(_loc3_[_loc4_]).material).type == param1)
            {
               _loc2_.push(_loc3_[_loc4_]);
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      override public function useMaterial(param1:int, param2:int, param3:Array) : void
      {
         SocketClient.instance.addEventListener(MaterialClient.cmdUseMaterial,this.onUseMaterial);
         MaterialClient.instance.useMaterial(this.materialType,param1,param2,param3);
      }
      
      private function onUseMaterial(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(MaterialClient.cmdUseMaterial,this.onUseMaterial);
         this.dispatchEvent(new MaterialUseEvent(MaterialUseEvent.MATERIAL_USE,param1.params));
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
         var viewCreator:ItemViewCreator = new ItemViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:ItemViewCreator = new ItemViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      public function getMyItemQuantityById(param1:int) : int
      {
         var _loc2_:UserItem = this.getMyItemById(param1);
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
         var viewCreator:ItemViewCreator = new ItemViewCreator();
         viewCreator.setView(container,materialId,function(param1:MaterialViewContainer):void
         {
            var _loc2_:Number = Math.max(param1.width,param1.height);
            param1.scaleX = param1.scaleY = ICON_STANDARD_SIZE / _loc2_;
            param1.x = (ICON_STANDARD_SIZE - param1.width) / 2;
            param1.y = (ICON_STANDARD_SIZE - param1.height) / 2;
         },this,domain);
      }
   }
}

