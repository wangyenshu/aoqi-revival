// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserClothes extends UserMaterial
   {
      
      public function UserClothes(param1:Material, param2:int, param3:int = 1)
      {
         super(param1,MaterialTypes.CLOTHES,param3,param2);
      }
      
      public function isWearing() : Boolean
      {
         return this.usedUp > 0 ? true : false;
      }
      
      public function wearingType() : int
      {
         return usedUp;
      }
      
      public function getParts() : Array
      {
         return (this.material as Clothes).parts;
      }
      
      override public function get material() : Material
      {
         return this._material as Material;
      }
   }
}

