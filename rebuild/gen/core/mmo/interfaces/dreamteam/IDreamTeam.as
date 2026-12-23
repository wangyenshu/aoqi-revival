// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dreamteam
{
   import mmo.interfaces.IInitService;
   import mmo.interfaces.IShowPanel;
   
   public interface IDreamTeam extends IShowPanel, IInitService
   {
      
      function setInventTime(param1:int) : void;
      
      function showHowToGetMengPanel(param1:int = 0) : void;
      
      function showIslandMap() : void;
      
      function showSpaceMap() : void;
      
      function playComeBackMovie() : void;
      
      function showIntroducePanel(param1:int) : void;
      
      function showTaskGuidePanel(param1:int = 0) : void;
      
      function showLegendaryGuidePanel() : void;
      
      function playGuideMovie(param1:Function = null) : void;
   }
}

