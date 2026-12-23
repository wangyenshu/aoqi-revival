// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.customformation
{
   import mmo.interfaces.formation.Formation;
   
   public interface IAQCustomFormationData
   {
      
      function getPetList() : Array;
      
      function getHelperPetInfos() : Array;
      
      function set helperPetTeamIds(param1:Array) : void;
      
      function set helperPetInfos(param1:Array) : void;
      
      function setCurrentFormation(param1:int, param2:int) : void;
      
      function get curFormation() : Formation;
      
      function get updateFormationFun() : Function;
      
      function getFormationList(param1:Boolean = false) : Array;
      
      function checkIsHelperOnFormation(param1:int) : Boolean;
      
      function checkIsAllHelpersOnFormation() : Boolean;
      
      function checkFormationIsAllHelpers() : Boolean;
      
      function checkIsHelper(param1:int) : Boolean;
      
      function cacheFormations() : void;
   }
}

