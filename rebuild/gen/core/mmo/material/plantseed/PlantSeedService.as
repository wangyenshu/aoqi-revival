// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.material.plantseed
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.plantseed.IPlantSeedService;
   import mmo.interfaces.material.plantseed.PlantSeed;
   import mmo.interfaces.material.plantseed.UserPlantSeed;

   public class PlantSeedService extends AbstractMaterialService implements IPlantSeedService
   {
      public function PlantSeedService()
      {
         super();
      }
      override public function init() : void
      {
         
      }
      override public function getMaterialById(param1:int) : Material
      {
         return null;
      }
      override public function getMaterialsMap() : Object
      {
         return null;
      }
      public function getSeedById(param1:int) : PlantSeed
      {
         return null;
      }
      public function getMySeedById(param1:int) : UserPlantSeed
      {
         return null;
      }
      public function getMySeeds() : Array
      {
         return null;
      }
      override public function get materialType() : int
      {
         return 0;
      }
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         return null;
      }
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         return null;
      }
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         return null;
      }
      public function getSeedByOutPutId(param1:int) : PlantSeed
      {
         return null;
      }
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         
      }
   }
}
