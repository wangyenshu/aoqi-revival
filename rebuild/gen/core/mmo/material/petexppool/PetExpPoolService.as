// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.petexppool
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.petexppool.IPetExpPoolService;
   import mmo.interfaces.material.petexppool.PetExpPoolEvent;
   import mmo.interfaces.material.petexppool.PetExpPoolItem;
   import mmo.interfaces.material.petexppool.UserPetExpItem;
   import mmo.material.petexppool.controller.PEPController;
   
   public class PetExpPoolService extends AbstractMaterialService implements IPetExpPoolService
   {
      
      private static const QUALITY_RULES:Object = {"1":"D1000000C5000000B"};
      
      private static const DATA:Object = {"1":new PetExpPoolItem(1,"经验","可用于提升精灵等级")};
      
      public function PetExpPoolService()
      {
         super();
         this.init();
      }
      
      override public function init() : void
      {
         this.getInfo(function():*
         {
         });
         this.initItems();
         this.initMyItems();
      }
      
      private function initItems() : void
      {
         this.materialsMap = DATA;
         this.applyQualityRules();
      }
      
      private function applyQualityRules() : void
      {
         var _loc1_:String = null;
         var _loc2_:Material = null;
         for(_loc1_ in QUALITY_RULES)
         {
            _loc2_ = this.materialsMap[_loc1_] as Material;
            if(_loc2_ != null)
            {
               _loc2_.setQualityRule(QUALITY_RULES[_loc1_] as String);
            }
         }
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:Number = NaN;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserPetExpItem = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.TYPE_EXP) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = Number(_loc3_.n);
            _loc6_ = int(_loc3_.uq);
            _loc7_ = this.getMaterialById(_loc4_);
            if(_loc7_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc8_ = new UserPetExpItem(_loc7_,_loc5_,_loc6_);
            this.addMyMaterial(_loc8_);
         }
         this.onInited();
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserPetExpItem(_loc4_,param2,param3);
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.TYPE_EXP;
      }
      
      override public function getMyMaterials() : Array
      {
         return getObjects().filter(function(param1:UserPetExpItem, param2:int, param3:Array):Boolean
         {
            return param1.quantityNumber != 0;
         });
      }
      
      override public function hasMaterial(param1:int) : Boolean
      {
         var _loc2_:UserPetExpItem = getMyMaterialById(param1) as UserPetExpItem;
         return _loc2_ != null && _loc2_.quantityNumber != 0;
      }
      
      public function getMyExp() : Number
      {
         return PEPController.instance().getModel().exp;
      }
      
      public function useExp(param1:Number) : void
      {
         PEPController.instance().getModel().handleUseExp({"de":param1});
      }
      
      public function switchExp(param1:String, param2:Function) : void
      {
         var cv:String = param1;
         var callback:Function = param2;
         PEPController.instance().switchExp(cv,function():void
         {
            dispatchEvent(new PetExpPoolEvent(PetExpPoolEvent.EXP_UPDATE,{}));
            ActUtil.applyCallback(callback);
         });
      }
      
      public function levelUp(param1:int, param2:String, param3:Function) : void
      {
         var pid:int = param1;
         var type:String = param2;
         var callback:Function = param3;
         PEPController.instance().levelUp(pid,type,function():void
         {
            dispatchEvent(new PetExpPoolEvent(PetExpPoolEvent.EXP_UPDATE,{}));
            ActUtil.applyCallback(callback);
         });
      }
      
      public function getInfo(param1:Function = null) : void
      {
         var callback:Function = param1;
         PEPController.instance().init(function():void
         {
            dispatchEvent(new PetExpPoolEvent(PetExpPoolEvent.EXP_UPDATE,{}));
            ActUtil.applyCallback(callback);
         });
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
         var viewCreator:PetExpViewCreator = new PetExpViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:PetExpViewCreator = new PetExpViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:PetExpViewCreator = new PetExpViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

