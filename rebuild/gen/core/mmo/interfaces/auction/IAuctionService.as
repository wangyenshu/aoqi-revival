// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.auction
{
   import mmo.interfaces.IInitService;
   
   public interface IAuctionService extends IInitService
   {
      
      function showAuctionCenter() : void;
      
      function showAcceptCargo() : void;
      
      function showTradeCardExchange() : void;
      
      function hasAcceptStuff() : Boolean;
      
      function showShopPanel() : void;
      
      function showBuyDiamondCardPanel() : void;
   }
}

