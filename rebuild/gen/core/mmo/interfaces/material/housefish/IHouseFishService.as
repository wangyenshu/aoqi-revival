// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.housefish
{
   import flash.display.DisplayObject;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   
   public interface IHouseFishService extends IMaterialService
   {
      
      function getFishById(param1:int) : HouseFish;
      
      function getFishManLevels() : Array;
      
      function getCapacityPrice(param1:int, param2:int) : CapacityPrice;
      
      function getSceneFish(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject;
   }
}

