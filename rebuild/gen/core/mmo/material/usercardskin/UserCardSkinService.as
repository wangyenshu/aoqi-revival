// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.usercardskin
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.usercardskin.IUserCardSkinService;
   import mmo.interfaces.material.usercardskin.UserCardSkinItem;
   
   public class UserCardSkinService extends AbstractMaterialService implements IUserCardSkinService
   {
      
      private static const DATA:Object = {
         "1":new UserCardSkinItem(1,"经典形象","","1","A"),
         "2":new UserCardSkinItem(2,"星之时","","1","A"),
         "3":new UserCardSkinItem(3,"玄澜幽意","","1","A"),
         "4":new UserCardSkinItem(4,"美食萌主","","1","A"),
         "5":new UserCardSkinItem(5,"夏浪星砂","","1","A"),
         "6":new UserCardSkinItem(6,"勇士传奇","","20260206","A"),
         "7":new UserCardSkinItem(7,"果宝战神","btnNewAct_baixingwelfarecenter2026_showMainPanel_1","1","A")
      };
      
      private var _curSkinId:int;
      
      public function UserCardSkinService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initItems();
         this.initMyItems();
         onInited();
      }
      
      private function initItems() : void
      {
         this.materialsMap = DATA;
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Material = null;
         var _loc7_:UserMaterial = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.USERCARD_SKIN) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_["ui"]);
            _loc5_ = int(_loc3_["us"]);
            if(_loc5_ > 0)
            {
               this._curSkinId = _loc4_;
            }
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc7_ = new UserMaterial(_loc6_,this.materialType,1,_loc5_);
            this.addMyMaterial(_loc7_);
         }
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.USERCARD_SKIN;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      public function getCurSkinId() : int
      {
         if(this._curSkinId <= 0)
         {
            this._curSkinId = 1;
         }
         return this._curSkinId;
      }
      
      public function setCurSkinId(param1:int) : void
      {
         this._curSkinId = param1;
         if(this._curSkinId <= 0)
         {
            this._curSkinId = 1;
         }
      }
      
      public function getAllItem() : Array
      {
         var _loc2_:UserCardSkinItem = null;
         var _loc1_:Array = [];
         for each(_loc2_ in DATA)
         {
            _loc1_.push(_loc2_);
         }
         return _loc1_;
      }
      
      public function getItem(param1:int) : UserCardSkinItem
      {
         return DATA[param1.toString()];
      }
      
      public function getTinyView(param1:int, param2:ApplicationDomain = null, param3:int = 0, param4:int = 0) : MaterialViewContainer
      {
         var id:int = param1;
         var domain:ApplicationDomain = param2;
         var width:int = param3;
         var height:int = param4;
         var onGetView:Function = function(param1:MaterialViewContainer):void
         {
            this.onGetView(id,param1);
         };
         var viewCreator:UserCardSkinCreator = new UserCardSkinCreator(true);
         return viewCreator.getView(id,onGetView,this,width,height,true,domain);
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):void
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:UserCardSkinCreator = new UserCardSkinCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:UserCardSkinCreator = new UserCardSkinCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:UserCardSkinCreator = new UserCardSkinCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

