// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IPetSkillMesService extends IInitService
   {
      
      function getPetSkillMes(param1:int) : Object;
      
      function getPetMes(param1:int) : Object;
      
      function getSkillAttributeIcon(param1:int) : Sprite;
      
      function getPetAttributeIconByRaceId(param1:int, param2:int = 1) : Sprite;
      
      function getPetAttributeTipsByRaceId(param1:int) : String;
      
      function getPetItemInfo(param1:int) : Object;
      
      function getPetEggIcon(param1:int) : Sprite;
      
      function getPetEggIconByRaceId(param1:int) : Sprite;
      
      function getPetAttributeTipsByattributeId(param1:int) : String;
      
      function getMaxRaceIdByEggId(param1:int) : int;
      
      function compareAttributeRelation(param1:int, param2:int, param3:int = -1) : int;
      
      function getPetPhase(param1:int) : int;
   }
}

