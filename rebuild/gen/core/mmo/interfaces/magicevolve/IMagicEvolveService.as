// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.magicevolve
{
   import mmo.interfaces.IInitService;
   
   public interface IMagicEvolveService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function showIntroPanel() : void;
      
      function showHandbook() : void;
      
      function showRankPanel() : void;
      
      function getMagicLevelByRaceId(param1:int) : int;
   }
}

