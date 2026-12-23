// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changepetskin
{
   public interface IPetSkinMultiForm
   {
      
      function get base() : IPetSkin;
      
      function get changeableRaceIds() : Array;
      
      function get changeableRaceIdsExcludeBase() : Array;
      
      function get changeableNames() : Array;
      
      function isChangeableWithMovie() : Boolean;
      
      function getCurrentRaceId(param1:int) : int;
      
      function setCurrentRaceId(param1:int, param2:int) : void;
   }
}

