// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.guardstone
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
   import mmo.interfaces.material.guardstone.GuardStone;
   import mmo.interfaces.material.guardstone.IGuardStoneService;
   import mmo.interfaces.material.guardstone.UserGuardStone;
   
   public class GuardStoneService extends AbstractMaterialService implements IGuardStoneService
   {
      
      public function GuardStoneService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initGuardStone();
         this.initMyGuardStone();
      }
      
      private function initGuardStone() : void
      {
         var _loc1_:String = "mmo.materialdata.GuardStoneData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
      }
      
      private function initMyGuardStone() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Material = null;
         var _loc7_:UserGuardStone = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService);
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.GUARD_STONE) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("找不到GuardStone:" + _loc4_ + "的定义");
            }
            _loc7_ = new UserGuardStone(_loc6_,_loc5_,0);
            this.addMyMaterial(_loc7_);
         }
         this.onInited();
      }
      
      public function getGuardStoneById(param1:int) : GuardStone
      {
         return this.getMaterialById(param1) as GuardStone;
      }
      
      public function getMyGuardStoneById(param1:int) : UserGuardStone
      {
         return this.getMyMaterialById(param1) as UserGuardStone;
      }
      
      public function getMyGuardStone() : Array
      {
         return this.getMyMaterials();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.GUARD_STONE;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserGuardStone(_loc4_,param2,param3);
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
         var viewCreator:GuardStoneViewCreator = new GuardStoneViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:GuardStoneViewCreator = new GuardStoneViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:GuardStoneViewCreator = new GuardStoneViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

