// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.furniture
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IFurnitureService extends IMaterialService
   {
      
      function getFurnitureById(param1:int) : Furniture;
      
      function getMyFurnitureById(param1:int) : UserFurniture;
      
      function getAllKits() : Vector.<FurnitureKitInfo>;
      
      function getFurnitureKitById(param1:int) : FurnitureKitInfo;
      
      function getViewInHouse(param1:int, param2:Function, param3:int = 0) : void;
   }
}

