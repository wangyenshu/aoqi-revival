// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petwarehouse
{
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import mmo.interfaces.IService;
   
   public interface IPetWarehouseService extends IService
   {
      
      function show() : void;
      
      function close() : void;
      
      function viewAllPetInWarehouse(param1:Function, param2:int = -1) : void;
      
      function sendPetToPackage(param1:PetWarehouseInfo) : void;
      
      function sendPetToPackageWithNoPanel(param1:PetWarehouseInfo) : void;
      
      function getCommonPetHouseFreeTips() : Sprite;
      
      function getCommonPetHouseFreeTipsG() : GComponent;
   }
}

