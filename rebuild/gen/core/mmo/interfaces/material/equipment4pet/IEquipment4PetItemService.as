// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.equipment4pet
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.MaterialViewContainer;
   
   public interface IEquipment4PetItemService extends IMaterialService
   {
      
      function getEquipment4PetItemById(param1:int) : Equipment4PetItem;
      
      function getIconByIdAndType(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null, param6:int = 0, param7:int = 1) : MaterialViewContainer;
   }
}

