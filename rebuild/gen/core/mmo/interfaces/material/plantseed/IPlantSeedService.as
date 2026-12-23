// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plantseed
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IPlantSeedService extends IMaterialService
   {
      
      function getSeedById(param1:int) : PlantSeed;
      
      function getMySeedById(param1:int) : UserPlantSeed;
      
      function getMySeeds() : Array;
      
      function getSeedByOutPutId(param1:int) : PlantSeed;
   }
}

