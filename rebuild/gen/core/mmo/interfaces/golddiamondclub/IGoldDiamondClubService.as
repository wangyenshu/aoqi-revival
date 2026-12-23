// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.golddiamondclub
{
   import mmo.interfaces.IInitService;
   
   public interface IGoldDiamondClubService extends IInitService
   {
      
      function getMyUserInfo() : UserGoldDiamondClubInfo;
      
      function showMainPanel() : void;
      
      function showNpcPanel() : void;
      
      function showMyCardPanel() : void;
      
      function checkNobleType(param1:int = 1, param2:Boolean = true) : Boolean;
      
      function showBuyScorePanel() : void;
      
      function showRightPanel(param1:int = -1, param2:int = -1) : void;
      
      function showBuyAndSellCardPanel(param1:int = 0) : void;
      
      function isFlowerDoubleOnline() : Boolean;
      
      function showFlowerDoubleIntroPanel(param1:Function, param2:Boolean = false) : void;
   }
}

