// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.coolpet
{
   import mmo.interfaces.IInitService;
   
   public interface ICoolPetService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function getCanChangeRaceIds() : Array;
      
      function getCoolPetRaceIds() : Array;
      
      function showHow2GetPanel() : void;
      
      function showIntro() : void;
   }
}

