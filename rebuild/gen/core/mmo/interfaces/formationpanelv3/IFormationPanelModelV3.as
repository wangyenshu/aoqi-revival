// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv3
{
   import flash.events.IEventDispatcher;
   import mmo.interfaces.formation.Formation;
   
   public interface IFormationPanelModelV3 extends IEventDispatcher
   {
      
      function get currentFormationId() : int;
      
      function get currentFormationPlanId() : int;
      
      function setCurrentFormationId(param1:int, param2:int) : void;
      
      function get petList() : Array;
      
      function get borrowedPetList() : Array;
      
      function getFormationById(param1:int, param2:int) : Formation;
      
      function updateFormation(param1:Formation) : void;
      
      function updateFormationName(param1:int, param2:int, param3:String) : void;
      
      function formationLevelUp(param1:int, param2:int) : void;
      
      function learnNewFormation() : void;
      
      function formationUpgrade() : void;
      
      function formationRename() : void;
      
      function save() : void;
      
      function setForbinUpPet(param1:Array) : void;
      
      function setPsCanNotDown(param1:Array) : void;
      
      function setBandDownPets(param1:Array) : void;
      
      function setAllowExchangePets(param1:Array) : void;
      
      function setOnlyPutOnPetToPos(param1:Object) : void;
      
      function refreshPet(param1:Array = null) : void;
      
      function refreshPetList(param1:Function = null) : void;
      
      function dispatchCancelOperation() : void;
      
      function isExit() : Boolean;
      
      function dispose() : void;
   }
}

