// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.wealthmanager
{
   import flash.display.MovieClip;
   import mmo.interfaces.IInitService;
   
   public interface IWealthManagerService extends IInitService
   {
      
      function showPanel() : void;
      
      function showExchange() : void;
      
      function showSimpleExchange() : void;
      
      function showPartyPanel() : void;
      
      function showFirstExchangePanel() : void;
      
      function showDiamondDetailPanel() : void;
      
      function getExchangeInfo(param1:Function) : void;
      
      function showExchageDiamondByNumPanel(param1:int, param2:Boolean = false, param3:String = "", param4:int = -1) : void;
      
      function updateDirectChargeWeeklyLimit(param1:MovieClip) : void;
      
      function showAobi2DiamonPanel(param1:Boolean = false) : void;
      
      function buyDirectly(param1:DirectBuyInfo) : void;
      
      function tryGetDiamondExchangePack(param1:int, param2:Function) : void;
      
      function buyDiamondExchangePack(param1:int) : void;
   }
}

