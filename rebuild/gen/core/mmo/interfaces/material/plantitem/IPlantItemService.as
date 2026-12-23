// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plantitem
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IPlantItemService extends IMaterialService
   {
      
      function getPlantItemById(param1:int) : PlantItem;
      
      function getMyPlantItemById(param1:int) : UserPlantItem;
      
      function getMyPlantItems() : Array;
   }
}

