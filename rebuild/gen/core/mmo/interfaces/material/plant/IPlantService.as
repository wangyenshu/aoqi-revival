// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import flash.display.DisplayObject;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   
   public interface IPlantService extends IMaterialService
   {
      
      function getMyFarmInfo() : UserFarmInfo;
      
      function harvestPlant(param1:UserPlant) : void;
      
      function updateFarmExp(param1:int) : Boolean;
      
      function expandFarmLand(param1:int) : void;
      
      function getPlantById(param1:int) : Plant;
      
      function getFarmLandByIndex(param1:int) : FarmLand;
      
      function getFarmLevels() : Array;
      
      function getFarmLevelUpByLevel(param1:int) : FarmLevelUp;
      
      function getWeatherLevels() : Array;
      
      function getWeatherSkills() : Array;
      
      function getScenePlant(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject;
   }
}

