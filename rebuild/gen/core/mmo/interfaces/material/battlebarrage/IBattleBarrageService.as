// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.battlebarrage
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   
   public interface IBattleBarrageService extends IMaterialService
   {
      
      function getBarrage(param1:int) : BattleBarrage;
      
      function getAllBarrage() : Array;
      
      function get isWatchMe() : Boolean;
      
      function get isOpenCV() : Boolean;
      
      function get playSpeed() : Number;
      
      function showList(param1:Function = null) : Sprite;
      
      function gotoGet(param1:int) : void;
      
      function getBarrageRes(param1:int, param2:int, param3:int, param4:int = 0, param5:int = 0, param6:ApplicationDomain = null, param7:Boolean = true, param8:Function = null) : Sprite;
      
      function transformToClientId(param1:int) : Array;
      
      function playCV(param1:BattleBarrage, param2:int, param3:ApplicationDomain) : void;
      
      function stopCV() : void;
   }
}

