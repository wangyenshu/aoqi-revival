// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.discountcard
{
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.UserMaterial;
   
   public interface IDiscountCardService extends IMaterialService
   {
      
      function getNewDiscountCard(param1:int, param2:int, param3:int, param4:int) : UserMaterial;
   }
}

