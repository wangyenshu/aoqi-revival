// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import mmo.interfaces.changeable.ChangeableObject;
   
   public class UserMaterial extends ChangeableObject
   {
      
      public static const propertyQuantity:String = "quantity";
      
      public static const propertyUseUp:String = "usedUp";
      
      protected var _materialId:int;
      
      protected var _materialType:int;
      
      protected var _extraInfo:Object;
      
      protected var _material:Material;
      
      private var _gatherTime:Number;
      
      public function UserMaterial(param1:Material, param2:int, param3:int, param4:int)
      {
         super();
         this._material = param1;
         this._materialId = param1.id;
         this._materialType = param2;
         this.setValue(propertyQuantity,param3);
         this.setValue(propertyUseUp,param4);
         this._gatherTime = new Date().time;
      }
      
      override public function setValue(param1:String, param2:Object) : void
      {
         var _loc3_:int = int(this.getValue(propertyQuantity));
         super.setValue(param1,param2);
         if(param1 == propertyQuantity)
         {
            if(param2 > _loc3_)
            {
               this._gatherTime = new Date().time;
            }
         }
      }
      
      public function get materialId() : int
      {
         return this._materialId;
      }
      
      public function get materialType() : int
      {
         return this._materialType;
      }
      
      public function get quantity() : int
      {
         return int(this.getValue(propertyQuantity));
      }
      
      public function get usedUp() : int
      {
         return int(this.getValue(propertyUseUp));
      }
      
      public function get available() : int
      {
         return this.quantity - this.usedUp;
      }
      
      public function get material() : Material
      {
         return this._material;
      }
      
      public function setExtraInfo(param1:String, param2:Object) : void
      {
         if(this._extraInfo == null)
         {
            this._extraInfo = {};
         }
         this._extraInfo[param1] = param2;
         if(param2 == null)
         {
            delete this._extraInfo[param1];
         }
      }
      
      public function getExtraInfo(param1:String) : Object
      {
         return this._extraInfo[param1];
      }
      
      public function setQuantity(param1:int) : void
      {
         this.setValue(propertyQuantity,param1);
      }
      
      public function get gatherTime() : Number
      {
         return this._gatherTime;
      }
      
      public function set gatherTime(param1:Number) : *
      {
         return this._gatherTime = param1;
      }
      
      override public function toString() : String
      {
         return "UesrMaterial：id: " + this._materialId + " type:" + this._materialType + " " + super.toString();
      }
   }
}

