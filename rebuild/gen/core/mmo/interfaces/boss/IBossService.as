// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.boss
{
   import mmo.interfaces.IService;
   
   public interface IBossService extends IService
   {
      
      function enterBossScene(param1:int) : void;
      
      function showExchangePanel() : void;
      
      function simulateChallenge() : void;
      
      function showTestRankPanel() : void;
      
      function showPetInfoPanel() : void;
   }
}

