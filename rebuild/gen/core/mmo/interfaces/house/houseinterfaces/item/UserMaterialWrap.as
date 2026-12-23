// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   import flash.geom.Point;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changeable.ChangeableObject;
   import mmo.interfaces.changeable.PropertyChangeEvent;
   import mmo.interfaces.house.HouseInfo;
   import mmo.interfaces.house.IFurnitureDecorator;
   import mmo.interfaces.house.IHouseService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserMaterialWrap extends ChangeableObject implements IDispose
   {
      
      public static const propertyAvailable:String = "available";
      
      private var _userMaterial:UserMaterial;
      
      private var _storageTableType:int = 0;
      
      private var _layoutInfos:Array = [];
      
      private var _creator:IFurnitureDecorator;
      
      private var _changeCount:int = 0;
      
      private var _editable:Boolean = true;
      
      private var _movable:Boolean = true;
      
      public function UserMaterialWrap(param1:UserMaterial, param2:IFurnitureDecorator)
      {
         super();
         this._userMaterial = param1;
         this._creator = param2;
         this._userMaterial.addEventListener(PropertyChangeEvent.onPropertyChanged,this.onUserMaterialChanged);
      }
      
      private function onUserMaterialChanged(param1:PropertyChangeEvent) : void
      {
         if(param1.property == UserMaterial.propertyQuantity || param1.property == UserMaterial.propertyUseUp)
         {
            this.dispatchPropertyChanged(propertyAvailable,0,this.available);
         }
      }
      
      protected function get userMaterial() : UserMaterial
      {
         return this._userMaterial;
      }
      
      public function get creator() : IFurnitureDecorator
      {
         return this._creator;
      }
      
      public function get itemType() : int
      {
         throw new Error("必须重写属性：itemType");
      }
      
      public function get fixPoint() : Point
      {
         return null;
      }
      
      public function get storageTableType() : int
      {
         return this._storageTableType;
      }
      
      public function set storageTableType(param1:int) : void
      {
         this._storageTableType = param1;
      }
      
      public function get material() : Material
      {
         return this._userMaterial.material;
      }
      
      public function get materialId() : int
      {
         return this._userMaterial.materialId;
      }
      
      public function get materialType() : int
      {
         return this._userMaterial.materialType;
      }
      
      public function get quantity() : int
      {
         return this._userMaterial.quantity;
      }
      
      public function get available() : int
      {
         if(this._userMaterial == null)
         {
            return 0;
         }
         return this._userMaterial.quantity - this._userMaterial.usedUp - this.changeCount;
      }
      
      public function get gatherTime() : Number
      {
         return this._userMaterial.gatherTime;
      }
      
      public function get isFix() : Boolean
      {
         return HouseItemTypes.isFixType(this.itemType);
      }
      
      public function get isExclude() : Boolean
      {
         return HouseItemTypes.isExcludeType(this.itemType);
      }
      
      protected function get changeCount() : int
      {
         return this._changeCount;
      }
      
      protected function set changeCount(param1:int) : void
      {
         var _loc2_:int = this._changeCount;
         this._changeCount = param1;
         this.dispatchPropertyChanged(propertyAvailable,_loc2_,param1);
      }
      
      public function getNewLayoutInfo(param1:int) : MaterialLayoutInfo
      {
         if(this.available == 0)
         {
            return null;
         }
         var _loc2_:MaterialLayoutInfo = MaterialLayoutInfo.createLayoutInfo(param1,this,this.getNextKey());
         ++this.changeCount;
         this._layoutInfos.push(_loc2_);
         return _loc2_;
      }
      
      public function buildLayoutInfo(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Object) : MaterialLayoutInfo
      {
         var _loc7_:* = MaterialLayoutInfo.buildLayoutInfo(param1,this,param2,param3,param4,param5,param6);
         this._layoutInfos.push(_loc7_);
         return _loc7_;
      }
      
      private function getNextKey() : int
      {
         var _loc1_:IHouseService = ServiceContainer.getService(IHouseService) as IHouseService;
         var _loc2_:HouseInfo = _loc1_.houseInfo;
         if(_loc2_ == null)
         {
            return 0;
         }
         return _loc2_.getNextFurnitureIndex();
      }
      
      public function unUse(param1:MaterialLayoutInfo) : Boolean
      {
         if(this.quantity == this.available)
         {
            return false;
         }
         var _loc2_:int = this._layoutInfos.indexOf(param1);
         if(_loc2_ == -1)
         {
            return false;
         }
         param1 = this._layoutInfos[_loc2_];
         param1.remove();
         --this.changeCount;
         if(param1.isNew)
         {
            this._layoutInfos.splice(_loc2_,1);
         }
         return true;
      }
      
      public function getChanges() : Array
      {
         var _loc2_:MaterialLayoutInfo = null;
         var _loc1_:Array = [];
         for each(_loc2_ in this._layoutInfos)
         {
            if(_loc2_.state == MaterialLayoutState.ADDED || _loc2_.state == MaterialLayoutState.MODIFIED || _loc2_.state == MaterialLayoutState.DELETED)
            {
               _loc1_.push(_loc2_);
            }
         }
         return _loc1_;
      }
      
      public function acceptChanges() : void
      {
         var _loc1_:MaterialLayoutInfo = null;
         this.changeCount = 0;
         for each(_loc1_ in this._layoutInfos)
         {
            _loc1_.accept();
         }
      }
      
      public function dispose() : void
      {
         var _loc1_:MaterialLayoutInfo = null;
         this._userMaterial.removeEventListener(PropertyChangeEvent.onPropertyChanged,this.onUserMaterialChanged);
         for each(_loc1_ in this._layoutInfos)
         {
            _loc1_.dispose();
         }
         this._layoutInfos = null;
         this._creator = null;
         this._userMaterial = null;
      }
      
      override public function toString() : String
      {
         return "\r--[UserMaterialWrap]：" + this._userMaterial + " changecount:" + this.changeCount + " available:" + this.available;
      }
   }
}

