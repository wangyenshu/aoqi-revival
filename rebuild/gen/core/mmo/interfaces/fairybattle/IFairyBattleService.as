// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fairybattle
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IInitService;
   
   public interface IFairyBattleService extends IInitService
   {
      
      function createExBattle(param1:Array, param2:Array, param3:int = 1, param4:int = 1) : void;
      
      function startFightSpaceFight(param1:Object, param2:Array, param3:int = 1, param4:int = 1) : void;
      
      function startSubFbFight(param1:Object, param2:Array, param3:int = 1, param4:int = 1, param5:DisplayObject = null) : void;
   }
}

