// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.item
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserItem extends UserMaterial
   {
      
      public function UserItem(param1:Material, param2:int, param3:int = 0)
      {
         super(param1,MaterialTypes.ITEM,param2,0);
      }
   }
}

