// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.fighter
{
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.interfaces.battle.avatar.IBattleAvatar;
   import mmo.interfaces.battle.data.FighterInfo;
   import mmo.interfaces.battle.data.RoundResult;
   import mmo.util.command.ISceneCommand;
   
   public interface IBattleFighter
   {
      
      function attack(param1:RoundResult, param2:Function) : void;
      
      function counterAttack(param1:RoundResult, param2:Function) : void;
      
      function slideBackward(param1:Function) : void;
      
      function set scale(param1:Number) : void;
      
      function showTips(param1:Sprite) : void;
      
      function fadeOut(param1:Function) : void;
      
      function showUp() : void;
      
      function get avatar() : IBattleAvatar;
      
      function get x() : Number;
      
      function get y() : Number;
      
      function get info() : FighterInfo;
      
      function get needFlip() : Boolean;
      
      function addToStage(param1:DisplayObjectContainer, param2:Number, param3:Number, param4:int = -1) : void;
      
      function get curHp() : Number;
      
      function set curHp(param1:Number) : void;
      
      function get curSp() : Number;
      
      function set curSp(param1:Number) : void;
      
      function updateCurHp() : void;
      
      function get maxHp() : Number;
      
      function set maxHp(param1:Number) : void;
      
      function get curPower() : int;
      
      function set curPower(param1:int) : void;
      
      function addBuff(param1:int, param2:Boolean = true, param3:Function = null) : void;
      
      function removeBuff(param1:int) : void;
      
      function doAction(param1:int) : MovieClip;
      
      function getTargetAction_BackGround(param1:int) : MovieClip;
      
      function get curActionTimeline() : MovieClip;
      
      function get curActionId() : int;
      
      function showEffect(param1:int, param2:Function, param3:Boolean = false) : void;
      
      function showEffectMovie(param1:MovieClip, param2:int, param3:Function, param4:Boolean = false) : void;
      
      function showMovie(param1:MovieClip, param2:Function) : void;
      
      function showSkillEffect(param1:int, param2:Boolean, param3:Function, param4:Boolean) : MovieClip;
      
      function showSummonEffect(param1:int, param2:Function) : MovieClip;
      
      function jumpTo(param1:Number, param2:Number, param3:Function) : void;
      
      function showBubble(param1:FighterInfo, param2:Number, param3:Number, param4:Function, param5:int = 0, param6:int = 0) : void;
      
      function showPowerBubble(param1:FighterInfo, param2:Number, param3:Number, param4:Function, param5:int = 0, param6:int = 0) : void;
      
      function embedCommand(param1:ISceneCommand, param2:*) : void;
      
      function resetAvatar(param1:Function) : void;
   }
}

