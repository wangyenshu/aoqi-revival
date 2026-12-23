// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.fight
{
   import mmo.interfaces.IInitService;
   
   public interface IPetFight extends IInitService
   {
      
      function fightWithOther(param1:String) : void;
      
      function fightWithTaskPet(param1:int, param2:int = -1, param3:Boolean = true, param4:Boolean = false, param5:int = -1) : void;
      
      function fightWithDailyTaskPet() : void;
      
      function fightWithTowerPet(param1:int) : void;
      
      function showGotChallengePanel(param1:String, param2:Boolean) : void;
      
      function matchArena(param1:Boolean = false) : Boolean;
      
      function leaveArena() : void;
      
      function autoFight() : void;
      
      function enableAutoFight() : void;
      
      function disableAutoFight() : void;
      
      function isFighting() : Boolean;
      
      function get canFight() : Boolean;
      
      function set canFight(param1:Boolean) : void;
      
      function fightWithBoss(param1:String, param2:int) : void;
      
      function fightWithTeamBoss(param1:String, param2:int) : void;
      
      function fightInCopy(param1:int) : void;
      
      function closeFightPanel() : void;
      
      function startFight(param1:int, param2:Boolean = false, param3:Object = null) : void;
      
      function fightInTrainingTower(param1:int, param2:int = 1, param3:Array = null) : void;
      
      function fightInMagicCubic(param1:int, param2:int, param3:Boolean) : void;
   }
}

