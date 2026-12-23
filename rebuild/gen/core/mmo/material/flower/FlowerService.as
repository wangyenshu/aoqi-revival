// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.flower
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.DateUtil;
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
   import mmo.interfaces.material.flower.Flower;
   import mmo.interfaces.material.flower.IFlowerService;
   import mmo.interfaces.material.flower.UserFlower;
   import mmo.material.client.MaterialClient;
   
   public class FlowerService extends AbstractMaterialService implements IFlowerService
   {
      
      private static const SPECIAL_DAYS_CONFIG:Array = ["2017:02:14","2017:02:15"];
      
      private static const SPECIAL_DAYS_DATA:Object = {
         "21":new Flower(21,"倾世玫瑰 ",1,9999,52000,52000,"气质、女神","A送B#花名#，你是我心中永远的女神！",4,999,false,0,0,false,9999,"爱与美的结合，既是美神的化身，又融入了爱的血液！将花送给好友，可以获得鲜花魅力/送花值52000点。"),
         "22":new Flower(22,"绝世流星",1,9999,52000,52000,"高贵、男神"," A送B#花名#，男神就是你，不用再怀疑！",4,999,false,0,0,false,9999,"犹如明星般闪耀、流星划过的地方便有你的身影！将花送给好友，可以获得鲜花魅力/送花值52000点。")
      };
      
      private var _updateMap:Object = null;
      
      private var _hasUpdate:Boolean;
      
      public function FlowerService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initFlowers();
         this.initMyFlowers();
      }
      
      private function initFlowers() : void
      {
         var _loc4_:Class = null;
         var _loc1_:String = "mmo.materialdata.FlowerData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         var _loc3_:String = "mmo.materialdata.update.FlowerData_Update";
         if(ApplicationDomain.currentDomain.hasDefinition(_loc3_))
         {
            _loc4_ = getDefinitionByName(_loc3_) as Class;
            this._updateMap = _loc4_["data"];
         }
         this._hasUpdate = false;
      }
      
      private function initMyFlowers() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Material = null;
         var _loc7_:UserFlower = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.FLOWER_ITEM) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc7_ = new UserFlower(_loc6_,_loc5_,0);
            this.addMyMaterial(_loc7_);
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.FLOWER_ITEM;
      }
      
      override public function getMaterialById(param1:int) : Material
      {
         if(this.checkSpecialDay() && SPECIAL_DAYS_DATA[param1] != null)
         {
            return SPECIAL_DAYS_DATA[param1];
         }
         if(this._updateMap != null && this._updateMap[param1] != null)
         {
            return this._updateMap[param1];
         }
         return this.materialsMap[param1];
      }
      
      private function checkSpecialDay() : Boolean
      {
         var _loc1_:Date = DateUtil.getServerTime();
         var _loc2_:Array = SPECIAL_DAYS_CONFIG[0].split(":");
         var _loc3_:Date = new Date(_loc2_[0],int(_loc2_[1]) - 1,_loc2_[2]);
         var _loc4_:Array = SPECIAL_DAYS_CONFIG[1].split(":");
         var _loc5_:Date = new Date(_loc4_[0],int(_loc4_[1]) - 1,_loc4_[2]);
         if(_loc1_.time > _loc3_.time && _loc1_.time < _loc5_.time)
         {
            return true;
         }
         return false;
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
         var _loc1_:Flower = null;
         if(this._updateMap == null)
         {
            return;
         }
         for each(_loc1_ in this._updateMap)
         {
            this.materialsMap[_loc1_.id] = _loc1_;
         }
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserFlower(_loc4_,param2,param3);
      }
      
      public function getFlowerById(param1:int) : Flower
      {
         return this.getMaterialById(param1) as Flower;
      }
      
      public function getMyFlowerById(param1:int) : UserFlower
      {
         return this.getMyMaterialById(param1) as UserFlower;
      }
      
      public function getMyFlowers() : Array
      {
         return this.getMyMaterials();
      }
      
      public function getFlowerViewById(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         return this.getView(param1,param2,param3,param4,param5);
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
         var viewCreator:FlowerViewCreator = new FlowerViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:FlowerViewCreator = new FlowerViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var container:Sprite = param1;
         var materialId:int = param2;
         var domain:ApplicationDomain = param3;
         var extraParams:Object = param4;
         var viewCreator:FlowerViewCreator = new FlowerViewCreator();
         viewCreator.setView(container,materialId,function(param1:MaterialViewContainer):void
         {
            var _loc2_:Number = Math.max(param1.width,param1.height);
            param1.scaleX = param1.scaleY = ICON_STANDARD_SIZE / _loc2_;
            param1.x = (ICON_STANDARD_SIZE - param1.width) / 2;
            param1.y = (ICON_STANDARD_SIZE - param1.height) / 2;
         },this,domain);
      }
      
      public function getMyFlowerQuantityById(param1:int) : int
      {
         var _loc2_:UserFlower = this.getMyFlowerById(param1);
         if(_loc2_ == null)
         {
            return 0;
         }
         return _loc2_.quantity;
      }
   }
}

