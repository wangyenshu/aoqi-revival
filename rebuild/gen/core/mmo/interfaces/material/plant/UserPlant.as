// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.interfaces.material.plant
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.plantseed.PlantSeed;

   public class UserPlant extends UserMaterial
   {
      public function UserPlant(param1:Material)
      {
         super(param1,MaterialTypes.PLANT,1,1);
      }
      public static function parse(param1:Object) : UserPlant
      {
         return null;
      }
      public function parseData(param1:Object) : void
      {
         
      }
      public function get userPlantId() : int
      {
         return 0;
      }
      public function get plantId() : int
      {
         return 0;
      }
      public function get landId() : int
      {
         return 0;
      }
      public function get currentSeason() : int
      {
         return 0;
      }
      public function get currentOutput() : int
      {
         return 0;
      }
      public function get currentState() : int
      {
         return 0;
      }
      public function get growTime() : int
      {
         return 0;
      }
      public function get needDayDesc() : String
      {
         return null;
      }
      public function get growRate() : int
      {
         return 0;
      }
      public function get growPhase() : int
      {
         return 0;
      }
      public function get growPhaseDesc() : String
      {
         return null;
      }
      public function get pickState() : int
      {
         return 0;
      }
      public function get hasPest() : Boolean
      {
         return false;
      }
      public function removePest() : void
      {
         
      }
      public function get hasWeed() : Boolean
      {
         return false;
      }
      public function removeWeed() : void
      {
         
      }
      public function get expPlus() : Number
      {
         return 0;
      }
      public function get outputPlus() : Number
      {
         return 0;
      }
      public function get magicOutput() : Number
      {
         return 0;
      }
      public function expIncrease() : Boolean
      {
         return false;
      }
      public function outputIncrease() : Boolean
      {
         return false;
      }
   }
}
