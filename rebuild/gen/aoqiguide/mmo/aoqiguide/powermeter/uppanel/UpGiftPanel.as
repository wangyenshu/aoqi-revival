// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.powermeter.uppanel
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.catalog.CatalogNames;
   import mmo.interfaces.catalog.IBookService;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.scene.SceneManager;
   
   public class UpGiftPanel extends InteractDialogBase
   {
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var _buyService:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
      
      public function UpGiftPanel()
      {
         super("aoqiguide/uppanel/upgift_res","mmo.aoqiguide.UpGift",true);
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         super.initComponent(param1);
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regRegexFunc("btnGoScene*",this.onGo);
         _clickHelper.regClickFunc("btnWhatGift",this.onShowGift);
         _clickHelper.regClickFunc("btnKingRoad",this.onKingRoad);
      }
      
      private function onGo(param1:String) : void
      {
         ModalDialogManager.getInstance().clearAll();
         var _loc2_:Array = param1.split("_");
         SceneManager.getInstance().loadScene(_loc2_[1]);
         this._interactHelper.addGuideArrow(_loc2_[1],new Point(parseFloat(_loc2_[2]),parseFloat(_loc2_[3])),parseFloat(_loc2_[4]));
      }
      
      private function onShowGift() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IBookService,function(param1:IBookService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showCatalogAt(CatalogNames.PET_CATALOG,14,1);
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

