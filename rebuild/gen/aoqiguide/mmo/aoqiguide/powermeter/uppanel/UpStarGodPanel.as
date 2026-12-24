// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.powermeter.uppanel
{
   import flash.geom.Point;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.catalog.CatalogNames;
   import mmo.interfaces.catalog.IBookService;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.scene.SceneManager;
   
   public class UpStarGodPanel extends InteractDialogBase
   {
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      public function UpStarGodPanel()
      {
         super("aoqiguide/uppanel/upgod_res","mmo.aoqiguide.UpGod",true);
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFunc("btnGoScene",this.onGo);
         _clickHelper.regClickFunc("btnWhatGod",this.onShow);
         _clickHelper.regClickFunc("btnKingRoad",this.onKingRoad);
      }
      
      private function onGo() : void
      {
         ModalDialogManager.getInstance().clearAll();
         SceneManager.getInstance().loadScene("xingshen");
         this._interactHelper.addGuideArrow("xingshen",new Point(323,191),315);
      }
      
      private function onShow() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IBookService,function(param1:IBookService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showCatalogAt(CatalogNames.PET_CATALOG,16,1);
         });
      }
      
      private function onKingRoad() : void
      {
         ServiceContainer.tryGetService(ICommonHud,function(param1:ICommonHud, param2:Object):void
         {
            param1.showHudPanel("kingroad");
         });
      }
   }
}

