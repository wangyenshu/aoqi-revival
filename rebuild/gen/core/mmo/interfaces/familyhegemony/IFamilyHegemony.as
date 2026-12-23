// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familyhegemony
{
   import mmo.interfaces.IInitService;
   
   public interface IFamilyHegemony extends IInitService
   {
      
      function showHegemonyPanel(param1:int) : void;
      
      function showRegulationPanel() : void;
      
      function getFamilyHegemonyPhase() : int;
   }
}

