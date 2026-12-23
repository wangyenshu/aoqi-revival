// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.petexppool
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserPetExpItem extends UserMaterial
   {
      
      public function UserPetExpItem(param1:Material, param2:Number, param3:int)
      {
         super(param1,MaterialTypes.TYPE_EXP,param2,param3);
         this.setValue(propertyQuantity,param2);
      }
      
      override public function get quantity() : int
      {
         throw new Error("UserPetExpItem 禁止读取 quantity；经验值可能超出 int 上限，必须使用 IPetExpPoolService.getMyExp():Number。");
      }
      
      override public function get available() : int
      {
         throw new Error("UserPetExpItem 禁止读取 available；经验值可能超出 int 上限，必须使用 IPetExpPoolService.getMyExp():Number。");
      }
      
      public function get quantityNumber() : Number
      {
         return Number(this.getValue(propertyQuantity));
      }
      
      public function setQuantityNumber(param1:Number) : void
      {
         setValue(propertyQuantity,param1);
      }
   }
}

