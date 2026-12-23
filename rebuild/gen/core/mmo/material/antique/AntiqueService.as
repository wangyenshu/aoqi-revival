// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.antique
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
   import mmo.interfaces.material.antique.Antique;
   import mmo.interfaces.material.antique.IAntiqueService;
   import mmo.interfaces.material.antique.UserAntique;
   
   public class AntiqueService extends AbstractMaterialService implements IAntiqueService
   {
      
      public function AntiqueService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initAntiques();
         this.initMyAntiques();
      }
      
      private function initAntiques() : void
      {
         var _loc1_:String = "mmo.materialdata.AntiqueData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
      }
      
      private function initMyAntiques() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Material = null;
         var _loc7_:UserAntique = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.ANTIQUE) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc7_ = new UserAntique(_loc6_,_loc5_,0);
            this.addMyMaterial(_loc7_);
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.ANTIQUE;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserAntique(_loc4_,param2,param3);
      }
      
      public function getAntiqueById(param1:int) : Antique
      {
         return this.getMaterialById(param1) as Antique;
      }
      
      public function getMyAntiqueById(param1:int) : UserAntique
      {
         return this.getMyMaterialById(param1) as UserAntique;
      }
      
      public function getAntiqueViewById(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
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
         var viewCreator:AntiqueCreator = new AntiqueCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:AntiqueCreator = new AntiqueCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:AntiqueCreator = new AntiqueCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
      
      public function getMyAntiqueQuantityById(param1:int) : int
      {
         var _loc2_:UserAntique = this.getMyAntiqueById(param1);
         if(_loc2_ == null)
         {
            return 0;
         }
         return _loc2_.quantity;
      }
   }
}

