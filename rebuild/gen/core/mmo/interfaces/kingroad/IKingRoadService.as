// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.kingroad
{
   import mmo.interfaces.IService;
   
   public interface IKingRoadService extends IService
   {
      
      function get isInitData() : Boolean;
      
      function initData() : void;
      
      function showKingRoadMap(param1:int = 0) : void;
      
      function sceneInit() : void;
      
      function get guardNameArray() : Array;
      
      function isFinish7boss() : Boolean;
      
      function isChallenge(param1:int) : Boolean;
      
      function setChallengeSuc(param1:int) : void;
      
      function checkIsPassAllDao(param1:Boolean = false) : Boolean;
      
      function getCurGuarderId() : int;
      
      function get curChallengeType() : int;
      
      function isPassAllFight(param1:int) : Boolean;
      
      function getGuarderRaceId(param1:int) : int;
      
      function getChallengeTypeById(param1:int) : int;
   }
}

