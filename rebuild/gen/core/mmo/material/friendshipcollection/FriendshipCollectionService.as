// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.friendshipcollection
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
   import mmo.interfaces.material.friendshipcollection.FriendshipCollection;
   import mmo.interfaces.material.friendshipcollection.IFriendshipCollectionService;
   import mmo.interfaces.material.friendshipcollection.UserFriendshipCollection;
   
   public class FriendshipCollectionService extends AbstractMaterialService implements IFriendshipCollectionService
   {
      
      private var _myItemCount:int = 0;
      
      public function FriendshipCollectionService()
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
         var _loc1_:String = "mmo.materialdata.FriendshipCollectionItemData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:String = null;
         var _loc9_:Number = NaN;
         var _loc10_:UserFriendshipCollection = null;
         this._myItemCount = 0;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.FRIENDSHIP_COLLECTION) as Array;
         for each(_loc3_ in _loc2_)
         {
            ++this._myItemCount;
            _loc4_ = int(_loc3_.n);
            _loc5_ = int(_loc3_.uq);
            _loc6_ = int(_loc3_.di);
            _loc7_ = this.getMaterialById(_loc6_);
            _loc8_ = _loc3_.sn;
            _loc9_ = Number(_loc3_.gd);
            if(_loc7_ == null)
            {
               throw new Error("没有 " + _loc6_);
            }
            _loc10_ = new UserFriendshipCollection(this._myItemCount,_loc6_,_loc8_,_loc9_,_loc7_,this.materialType);
            this.addMyMaterial(_loc10_);
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.FRIENDSHIP_COLLECTION;
      }
      
      public function getItemById(param1:int) : FriendshipCollection
      {
         return this.getMaterialById(param1) as FriendshipCollection;
      }
      
      public function getMyItemById(param1:int) : UserFriendshipCollection
      {
         return this.getMyMaterialById(param1) as UserFriendshipCollection;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         throw new Error("FriendshipCollectionService使用getNewCollection方法添加新物品");
      }
      
      public function getNewCollection(param1:int, param2:String, param3:Number) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate define id:" + param1);
         }
         ++this._myItemCount;
         return new UserFriendshipCollection(this._myItemCount,param1,param2,param3,_loc4_,this.materialType);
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
         var viewCreator:FriendshipCollectionViewCreator = new FriendshipCollectionViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:FriendshipCollectionViewCreator = new FriendshipCollectionViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:FriendshipCollectionViewCreator = new FriendshipCollectionViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

