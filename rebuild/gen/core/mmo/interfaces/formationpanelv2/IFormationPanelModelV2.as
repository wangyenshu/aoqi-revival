// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv2
{
   import flash.events.IEventDispatcher;
   import mmo.interfaces.formation.Formation;
   
   public interface IFormationPanelModelV2 extends IEventDispatcher
   {
      
      function get currentFormationId() : int;
      
      function set currentFormationId(param1:int) : void;
      
      function get petList() : Array;
      
      function get borrowedPetList() : Array;
      
      function getFormationById(param1:int) : Formation;
      
      function updateFormation(param1:Formation) : void;
      
      function formationLevelUp(param1:int, param2:int) : void;
      
      function learnNewFormation() : void;
      
      function formationUpgrade() : void;
      
      function save() : void;
      
      function dispose() : void;
      
      function refreshPet(param1:Array = null) : void;
   }
}

