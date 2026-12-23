// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.luoshagaintest
{
   import mmo.interfaces.IInitService;
   
   public interface ILuoShaGainTest extends IInitService
   {
      
      function getLuoShaGainInfo() : LuoShaGainInfo;
      
      function showComic() : void;
      
      function unlockSeal_KuangSha() : void;
      
      function callCoagent(param1:int) : void;
      
      function challengeMonster(param1:int) : void;
      
      function showUnLockGroundPanel() : void;
      
      function showUnLockSandPanel() : void;
      
      function showLuoShaGainGuidPanel() : void;
      
      function showUnLockGroundMovie(param1:Function = null) : void;
      
      function showUnLockSandMovie(param1:Function = null) : void;
      
      function showDefyMonsterHeartPanel() : void;
      
      function showDefySteadyStonePanel() : void;
      
      function showDefyQuickSandPanel() : void;
   }
}

