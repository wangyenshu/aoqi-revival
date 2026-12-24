// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.powermeter.uppanel
{
   import flash.geom.Point;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.catalog.CatalogNames;
   import mmo.interfaces.catalog.IBookService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.scene.SceneManager;
   
   public class UpStudyPanel extends InteractDialogBase
   {
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var _buyService:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
      
      public function UpStudyPanel()
      {
         super("aoqiguide/uppanel/upstudy_res","mmo.aoqiguide.UpStudy",true);
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regRegexFunc("btnGoScene*",this.onGo);
         _clickHelper.regClickFunc("btnWhatStudy",this.onShow);
         TipsHelper.addSingleConainerMaterialsTips(_res,true);
      }
      
      private function onGo(param1:String) : void
      {
         ModalDialogManager.getInstance().clearAll();
         var _loc2_:Array = param1.split("_");
         SceneManager.getInstance().loadScene(_loc2_[1]);
         if(_loc2_.length > 2)
         {
            this._interactHelper.addGuideArrow(_loc2_[1],new Point(parseFloat(_loc2_[2]),parseFloat(_loc2_[3])),parseFloat(_loc2_[4]));
         }
      }
      
      private function onShow() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IBookService,function(param1:IBookService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showCatalogAt(CatalogNames.PET_CATALOG,13,1);
         });
      }
      
      private function onBuy(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.split("_")[1]);
         var _loc3_:int = parseInt(param1.split("_")[2]);
         this._buyService.showBuySingleMaterialPanel(_loc2_,_loc3_);
      }
   }
}

