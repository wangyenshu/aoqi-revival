// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm.farmplant
{
   import flash.display.DisplayObject;
   import mmo.interfaces.farm.IFarmInteract;
   
   public interface IFarmPlantService extends IFarmInteract
   {
      
      function getLandById(param1:int) : DisplayObject;
      
      function getLandByLandId(param1:int) : DisplayObject;
      
      function refreshFarmPlant() : void;
      
      function oneKeyPickUp() : void;
   }
}

