// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.interfaces.material.plant
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.plantseed.IPlantSeedService;
   import mmo.interfaces.material.plantseed.PlantSeed;

   public class Plant extends Material
   {
      public function Plant(param1:int, param2:int, param3:int, param4:String, param5:String)
      {
         super(param1,MaterialTypes.PLANT,param4,0,0,false,0,false,0,param5);
      }
      public function getPlantId() : int
      {
         return 0;
      }
      public function getSeedId() : int
      {
         return 0;
      }
      public function get outputId() : int
      {
         return 0;
      }
      public function get growSeason() : int
      {
         return 0;
      }
      public function get needTime() : int
      {
         return 0;
      }
      public function get gainExp() : int
      {
         return 0;
      }
      public function get expectOutput() : int
      {
         return 0;
      }
   }
}
