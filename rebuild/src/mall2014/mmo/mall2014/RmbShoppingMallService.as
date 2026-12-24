// REBUILT: the 2014 奥奇商城 service (IRmbShoppingMallPanel; see MallPanel). The bar's 商城 button
// and the game's code call it; a second call closes the mall.
package mmo.mall2014
{
   import flash.display.MovieClip;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.rmbshoppingmall.IRmbShoppingMallPanel;
   import mmo.loader.layer.LayerManager;

   public class RmbShoppingMallService extends EventDispatcher implements IRmbShoppingMallPanel
   {
      private static var panel:MallPanel;

      public function RmbShoppingMallService()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showPanel() : void
      {
         this.showRmbShoppingMallPanel();
      }

      public function showRmbShoppingMallPanel(param1:int = 0, param2:int = 0) : void
      {
         if(RmbShoppingMallService.panel != null && RmbShoppingMallService.panel.parent != null)
         {
            RmbShoppingMallService.panel.hide();
            return;
         }
         if(RmbShoppingMallService.panel == null)
         {
            RmbShoppingMallService.panel = new MallPanel();
         }
         RmbShoppingMallService.panel.x = int((960 - MallPanel.W) / 2);
         RmbShoppingMallService.panel.y = 12;
         LayerManager.getBaseApp().addChild(RmbShoppingMallService.panel);
         RmbShoppingMallService.panel.open(param1);
      }

      /** The 精灵 of the mall: its page of 精灵 eggs. */
      public function showBuyPetPanel(param1:int, param2:Function = null, param3:MovieClip = null) : void
      {
         this.showRmbShoppingMallPanel(MallPanel.TAB_PETS);
      }

      public function showBuyPetBagPanel(param1:int, param2:Function = null, param3:MovieClip = null) : void
      {
         this.showRmbShoppingMallPanel(MallPanel.TAB_PETS);
      }
   }
}
