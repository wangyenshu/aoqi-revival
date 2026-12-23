// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.playermovestateservice
{
   import mmo.interfaces.IInitService;
   
   public interface IPlayerMoveStateService extends IInitService
   {
      
      function changeMyWoveState(param1:String, param2:int = 0, param3:Boolean = false) : void;
      
      function getPlayerMoveState(param1:String) : String;
      
      function getOrgFollowPetId() : int;
      
      function getOrgRidePetId() : int;
      
      function getOrgFlyClothId() : int;
   }
}

