// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.riddlingpet
{
   import mmo.interfaces.IInitService;
   
   public interface IRiddlingPetService extends IInitService
   {
      
      function showRiddlingPanel() : void;
      
      function showPetDetail(param1:int) : void;
      
      function showIcon(param1:Number) : void;
      
      function removeIcon() : void;
      
      function getAllRiddlingPetRaceIds() : Array;
      
      function getAllRiddlingPetRareRaceIds() : Array;
   }
}

