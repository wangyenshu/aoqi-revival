// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.materialcount
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserMaterialCount extends UserMaterial
   {
      
      private var _isOpen:Boolean;
      
      public function UserMaterialCount(param1:Material, param2:int, param3:int = 0, param4:Boolean = false)
      {
         super(param1,MaterialTypes.MATERIAL_COUNT,param2,param3);
         this._isOpen = param4;
      }
      
      public function get isOpen() : Boolean
      {
         return this._isOpen;
      }
      
      public function set isOpen(param1:Boolean) : void
      {
         this._isOpen = param1;
      }
   }
}

