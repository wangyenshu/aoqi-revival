// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.service
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.battle.entity.IBattle;
   import mmo.interfaces.battle.entity.IBattleSequential;
   import mmo.interfaces.battle.word.BattleWordResult;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.formation.Formation;
   
   public interface IBattleService extends IInitService
   {
      
      function fightWithWildPet(param1:int, param2:int) : void;
      
      function fightTaskMonster(param1:int, param2:String) : void;
      
      function homesteadChallenge(param1:int, param2:String) : void;
      
      function customFight(param1:Object, param2:Object) : void;
      
      function fightWithPlayer(param1:String) : void;
      
      function checkCanFight(param1:Boolean = false, param2:Formation = null) : Boolean;
      
      function checkCanFightSeries(param1:Array) : Boolean;
      
      function checkCanFightWithoutTeam(param1:Boolean = false, param2:Formation = null) : Boolean;
      
      function playBattleResult(param1:Object, param2:BattleParams = null, param3:Boolean = false) : IBattle;
      
      function playBattleResultWithCallbackAndSetOperionVisible(param1:Object, param2:Function, param3:BattleParams = null, param4:* = false) : void;
      
      function playBattleResultWithCallback(param1:Object, param2:Function, param3:BattleParams = null) : void;
      
      function playBattleResultWithResultCode(param1:Object, param2:Function, param3:BattleParams = null) : void;
      
      function playBattleFlow(param1:Object, param2:BattleParams = null) : IBattle;
      
      function playSequentialBattleResult(param1:Array, param2:Array, param3:BattleParams = null) : IBattleSequential;
      
      function checkIsFormationEmptyWithCallback(param1:Function) : Boolean;
      
      function checkHasAvailableMonsterWithCallback(param1:Function) : Boolean;
      
      function isFighting() : Boolean;
      
      function invitePvp(param1:String, param2:String) : void;
      
      function cancelPvpInvite(param1:String) : void;
      
      function acceptPvpInvite(param1:String) : void;
      
      function refusePvpInvite(param1:String) : void;
      
      function fightMirroPlayer(param1:String) : void;
      
      function checkFightPowerEnough(param1:int, param2:Function, param3:Function = null, param4:Sprite = null) : Boolean;
      
      function playTeamBattleResult(param1:Array, param2:BattleParams = null) : IBattle;
      
      function playTeamBattleFlow(param1:Array, param2:BattleParams = null) : IBattle;
      
      function playBattleResultByWords(param1:Object, param2:IBattleConfig) : BattleWordResult;
      
      function setForceSimpleBattleRes(param1:*) : void;
      
      function setIsuseH5Battle(param1:Boolean) : void;
      
      function getSimpleResState() : int;
      
      function setSimpleResState(param1:int) : void;
      
      function getShowBuffStateByKey(param1:String) : Boolean;
      
      function setShowBuffStateByKey(param1:Boolean, param2:String) : void;
      
      function setBattleUserInfo(param1:Object) : void;
   }
}

