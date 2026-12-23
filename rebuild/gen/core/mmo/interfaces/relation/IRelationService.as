// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.relation
{
   import mmo.interfaces.IInitService;
   
   public interface IRelationService extends IInitService
   {
      
      function parseRelationData(param1:Array) : Array;
      
      function getPetRelationTeams(param1:int) : Array;
      
      function getRelationEffect(param1:int, param2:Array = null) : IRelationEffect;
      
      function showGuidePanel() : void;
      
      function showTeamListPanel(param1:int = -1, param2:int = -1) : void;
      
      function showPetTeamListPanel(param1:int) : void;
      
      function get isRelationsUpdated() : Boolean;
   }
}

