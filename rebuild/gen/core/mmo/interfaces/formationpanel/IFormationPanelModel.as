// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel
{
   import flash.events.IEventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.formation.Formation;
   import mmo.interfaces.formation.FormationPetInfo;
   
   public interface IFormationPanelModel extends IEventDispatcher, IDispose
   {
      
      function get domain() : ApplicationDomain;
      
      function set domain(param1:ApplicationDomain) : void;
      
      function get formationList() : Array;
      
      function get petList() : Array;
      
      function get borrowedPetList() : Array;
      
      function set currentFormationId(param1:int) : void;
      
      function get currentFormationId() : int;
      
      function getFormationById(param1:int) : Formation;
      
      function updateFormation(param1:Formation) : void;
      
      function get totalFightPower() : int;
      
      function updateFormaitonHeroSkill() : void;
      
      function updateFormationPsychicsSkill() : void;
      
      function updateFormationTransformSkill(param1:Array) : void;
      
      function get isAttackOrderShow() : Boolean;
      
      function setAttackOrderState(param1:Boolean) : void;
      
      function formationLevelUp() : void;
      
      function learnNewFormation() : void;
      
      function get totalSpeed() : int;
      
      function toCacheObj(param1:Boolean = false) : Object;
      
      function invalidatePetList(param1:FormationPetInfo = null, param2:Array = null) : void;
   }
}

