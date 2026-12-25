// REBUILT: the VIP handbook service (IVipHandbookService). The control bar's VIP badge, for a VIP,
// and the game's code that names the handbook open it: a book of the handbook's pages of 2014.
package mmo.viphandbook2014
{
   import flash.events.EventDispatcher;
   import mmo.common.AlignType;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.viphandbook.IVipHandbookService;

   public class VipHandbook2014 extends EventDispatcher implements IVipHandbookService
   {
      private var panel:HandbookPanel;

      public function VipHandbook2014()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      /** Opens the book; page: a page's number (viphandbookres/page/page<N>), 0 the first. */
      public function show(param1:int = 3, param2:int = 0) : void
      {
         if(this.panel == null)
         {
            this.panel = new HandbookPanel(this);
         }
         this.panel.goToPage(param2);
         if(this.panel.parent == null)
         {
            ModalDialogManager.getInstance().addModalDialog(this.panel, AlignType.NONE, PanelEffect.NONE, true, int((960 - HandbookPanel.W) / 2), int((560 - HandbookPanel.H) / 2));
         }
      }

      public function dismiss() : void
      {
         if(this.panel != null && this.panel.parent != null)
         {
            ModalDialogManager.getInstance().removeModalDialog(this.panel);
         }
      }

      public function getVipPrivilegeConfigIds() : Array
      {
         return [];
      }
   }
}
