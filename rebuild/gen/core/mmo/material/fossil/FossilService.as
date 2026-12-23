// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.fossil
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
   import mmo.interfaces.material.fossil.Fossil;
   import mmo.interfaces.material.fossil.IFossilService;
   import mmo.interfaces.material.fossil.UserFossil;
   
   public class FossilService extends AbstractMaterialService implements IFossilService
   {
      
      public function FossilService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initFossils();
         this.initMyFossils();
      }
      
      private function initFossils() : void
      {
         var _loc1_:String = "mmo.materialdata.FossilData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
      }
      
      private function initMyFossils() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Material = null;
         var _loc7_:UserFossil = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.FOSSIL) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc7_ = new UserFossil(_loc6_,_loc5_,0);
            this.addMyMaterial(_loc7_);
         }
         this.onInited();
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
         return new UserFossil(_loc4_,param2,param3);
      }
      
      public function getFossilById(param1:int) : Fossil
      {
         return this.getMaterialById(param1) as Fossil;
      }
      
      public function getMyFossilById(param1:int) : UserFossil
      {
         return this.getMyMaterialById(param1) as UserFossil;
      }
      
      public function getFossilViewById(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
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
         var viewCreator:FossilCreator = new FossilCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:FossilCreator = new FossilCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:FossilCreator = new FossilCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
      
      public function getMyFossilQuantityById(param1:int) : int
      {
         var _loc2_:UserFossil = this.getMyFossilById(param1);
         if(_loc2_ == null)
         {
            return 0;
         }
         return _loc2_.quantity;
      }
   }
}

