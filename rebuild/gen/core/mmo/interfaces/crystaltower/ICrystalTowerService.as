// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.crystaltower
{
   import mmo.interfaces.IInitService;
   
   public interface ICrystalTowerService extends IInitService
   {
      
      function enterCrystalTower() : void;
      
      function leaveCrystalTower() : void;
      
      function showRulePanel() : void;
      
      function showIntroducePanel() : void;
      
      function showEntrancePanel() : void;
      
      function showReviveConfirmPanel() : void;
      
      function attack() : void;
      
      function defense() : void;
      
      function useBomb() : void;
      
      function revive() : void;
      
      function reviveNotify() : void;
      
      function get myScore() : int;
      
      function get myReviveTimeInMS() : Number;
      
      function get historyReviveTime() : int;
      
      function getTowerState() : int;
      
      function getBattleState() : int;
      
      function getMyPlayerState() : int;
      
      function getCrystalTowerConfig() : ICrystalTowerConfig;
      
      function getBoundaryCurHp() : int;
      
      function getBoundaryMaxHp() : int;
      
      function getTowerCurHp() : int;
      
      function getTowerMaxHp() : int;
      
      function getAttCampMemberNum() : int;
      
      function getDefCampMemberNum() : int;
      
      function getBattleInfos() : Array;
   }
}

