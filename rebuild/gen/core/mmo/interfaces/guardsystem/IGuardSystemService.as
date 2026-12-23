// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.guardsystem
{
   import flash.display.InteractiveObject;
   import mmo.interfaces.IService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IGuardSystemService extends IService
   {
      
      function showGuardEquipPanel(param1:PetBriefInfo, param2:Function = null) : void;
      
      function showGuardBookPanel() : void;
      
      function showGetGuardStonePanel() : void;
      
      function showGuardSpecification() : void;
      
      function addGuardStoneTips(param1:InteractiveObject, param2:int) : void;
      
      function showGuardStoneShopPanel() : void;
   }
}

