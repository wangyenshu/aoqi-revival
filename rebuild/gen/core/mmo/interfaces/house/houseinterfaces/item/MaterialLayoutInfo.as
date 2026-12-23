// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   import mmo.interfaces.IDispose;
   import mmo.loader.common.datastructures.HashMap;
   
   public class MaterialLayoutInfo implements IDispose
   {
      
      private var _isNew:Boolean = false;
      
      private var _isRemoved:Boolean = false;
      
      private var _data:MaterialLayoutData;
      
      private var _originData:MaterialLayoutData;
      
      private var _source:UserMaterialWrap;
      
      private var modifyProperties:HashMap = new HashMap();
      
      public function MaterialLayoutInfo(param1:int, param2:UserMaterialWrap, param3:int, param4:int, param5:int, param6:int, param7:Object)
      {
         super();
         this._data = new MaterialLayoutData(param1,param3,param4,param5,param6,param7);
         this._originData = this._data.clone();
         this._source = param2;
      }
      
      public static function createLayoutInfo(param1:int, param2:UserMaterialWrap, param3:int) : MaterialLayoutInfo
      {
         var _loc4_:MaterialLayoutInfo = new MaterialLayoutInfo(param1,param2,param3,int.MAX_VALUE,int.MAX_VALUE,0,null);
         _loc4_._isNew = true;
         return _loc4_;
      }
      
      public static function buildLayoutInfo(param1:int, param2:UserMaterialWrap, param3:int, param4:int, param5:int, param6:int, param7:Object) : *
      {
         return new MaterialLayoutInfo(param1,param2,param3,param4,param5,param6,param7);
      }
      
      public function get houseId() : int
      {
         return this._data.houseId;
      }
      
      public function get source() : UserMaterialWrap
      {
         return this._source;
      }
      
      public function get key() : int
      {
         return this._data.key;
      }
      
      public function get x() : int
      {
         return this._data.x;
      }
      
      public function set x(param1:int) : void
      {
         if(this._originData.x != param1)
         {
            this.addModifyProperty("x");
         }
         else
         {
            this.removeModifyProperty("x");
         }
         this._data.x = param1;
      }
      
      public function get y() : int
      {
         return this._data.y;
      }
      
      public function set y(param1:int) : void
      {
         if(this._originData.y != param1)
         {
            this.addModifyProperty("y");
         }
         else
         {
            this.removeModifyProperty("y");
         }
         this._data.y = param1;
      }
      
      public function get angle() : int
      {
         return this._data.angle;
      }
      
      public function set angle(param1:int) : void
      {
         if(this._originData.angle != param1)
         {
            this.addModifyProperty("angle");
         }
         else
         {
            this.removeModifyProperty("angle");
         }
         this._data.angle = param1;
      }
      
      public function get extData() : Object
      {
         return this._data.extData;
      }
      
      public function set extData(param1:Object) : void
      {
         if(this._originData.extData != param1)
         {
            this.addModifyProperty("extData");
         }
         else
         {
            this.removeModifyProperty("extData");
         }
         this._data.extData = param1;
      }
      
      public function remove() : void
      {
         this._isRemoved = true;
         this.x = 0;
         this.y = 0;
      }
      
      public function get isNew() : Boolean
      {
         return this._isNew;
      }
      
      public function get state() : int
      {
         if(this.isNew && this._isRemoved)
         {
            return MaterialLayoutState.UNUSED;
         }
         if(this._isRemoved)
         {
            return MaterialLayoutState.DELETED;
         }
         if(this.isNew)
         {
            return MaterialLayoutState.ADDED;
         }
         if(this.modifyProperties.isEmpty())
         {
            return MaterialLayoutState.UNCHANGE;
         }
         return MaterialLayoutState.MODIFIED;
      }
      
      private function addModifyProperty(param1:String) : void
      {
         this.modifyProperties.add(param1,1);
      }
      
      private function removeModifyProperty(param1:String) : void
      {
         this.modifyProperties.remove(param1);
      }
      
      public function accept() : void
      {
         if(this.state == MaterialLayoutState.UNCHANGE)
         {
            return;
         }
         this._originData = this._data.clone();
         this._isNew = false;
         this._isRemoved = false;
         this.modifyProperties.clear();
      }
      
      public function toString() : String
      {
         return this.source.toString() + "\r ----[MaterialLayoutInfo]" + "\r       [originData] " + this._originData + "\r       [data]       " + this._data + "\r       [state] " + this.state;
      }
      
      public function dispose() : void
      {
         this._originData = null;
         this._data = null;
         this._source = null;
      }
   }
}

