// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petcollection
{
   public interface IPetRaceFilter
   {
      
      function isAcceptable(param1:int) : Boolean;
      
      function hasSelected(param1:int) : Boolean;
      
      function getSelectedPsychicsRaceIds() : Array;
      
      function hasAnySelected() : Boolean;
      
      function resetAllSelections() : void;
   }
}

