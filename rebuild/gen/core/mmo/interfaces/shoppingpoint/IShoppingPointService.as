// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoppingpoint
{
   import mmo.interfaces.IInitService;
   
   public interface IShoppingPointService extends IInitService
   {
      
      function showMainPanel(param1:int = 0, param2:int = 0) : void;
      
      function showMainPanelById(param1:int = 0, param2:int = 0) : void;
      
      function tryShowTurnCardPanel() : Boolean;
      
      function showLimitExchangePanel() : void;
      
      function showBuyMoodPanel() : *;
      
      function showMoodIntroPanel() : *;
   }
}

