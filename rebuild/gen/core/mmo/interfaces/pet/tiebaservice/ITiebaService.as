// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.tiebaservice
{
   import mmo.interfaces.IService;
   
   public interface ITiebaService extends IService
   {
      
      function showPetCommentsPanel(param1:int) : void;
      
      function showPlayerCommentsPanel(param1:int) : void;
      
      function loadOneComment(param1:int, param2:Function, param3:int = 0) : void;
      
      function giveAGood(param1:ITiebaComment, param2:Function) : void;
      
      function getGroupByRaceId(param1:int) : ITiebaGroup;
      
      function getGroupByGroupId(param1:int) : ITiebaGroup;
   }
}

