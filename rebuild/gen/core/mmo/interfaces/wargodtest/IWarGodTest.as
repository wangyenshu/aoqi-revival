// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.wargodtest
{
   import mmo.interfaces.IInitService;
   
   public interface IWarGodTest extends IInitService
   {
      
      function getWarGodInfo() : WarGodInfo;
      
      function showComic() : void;
      
      function showRulePanel() : void;
      
      function summonWarSpirit(param1:int) : void;
      
      function challengeWarSpirit() : void;
   }
}

