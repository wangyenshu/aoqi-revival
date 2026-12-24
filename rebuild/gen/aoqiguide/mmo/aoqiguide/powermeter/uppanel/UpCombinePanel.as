// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.powermeter.uppanel
{
   import flash.display.MovieClip;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.dialog.common.CommonDialogBase;
   import mmo.common.dialog.common.strategy.TabHostStrategy;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.catalog.CatalogNames;
   import mmo.interfaces.catalog.IBookService;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class UpCombinePanel extends CommonDialogBase
   {
      
      private static const ORIGIN_EXP_FRAME:int = 1;
      
      private static const ORIGIN_GOLD_FRAME:int = 2;
      
      private static const ORIGIN_JINDOU_FRAME:int = 6;
      
      private static const MORE_EXP_FRAME:int = 11;
      
      private static const MORE_GOLD_FRAME:int = 12;
      
      private static const MORE_JINDOU_FRAME:int = 13;
      
      private var _defaultTabId:int;
      
      public function UpCombinePanel(param1:int = 0)
      {
         this._defaultTabId = param1;
         super("aoqiguide/uppanel/upcombine_res","mmo.aoqiguide.UpCombine");
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         var _loc1_:TabHostStrategy = new TabHostStrategy(10,this.onTabChangeFunc,this._defaultTabId);
         this.addStrategy(_loc1_);
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         this.regClickFunc("btnMoreGold",this.onClickMoreGold);
         this.regClickFunc("btnMoreExp",this.onClickMoreExp);
         this.regClickFunc("btnMoreJinDou",this.onClickMoreJinDou);
         this.regClickFunc("btnWhatGod",this.onClickWhatGod);
         this.regClickFunc("btnWhatGift",this.onClickShowGift);
         this.regClickFunc("btnBraveTrial",this.onClickBraveTrial);
         this.regClickFunc("btnSwim",this.onClickSwim);
         this.regRegexFunc("btnBuyMaterial_([0-9]+[_])*",this.onClickBuy);
         this.regRegexFunc("btnGo_*",this.onClickGo);
      }
      
      override protected function onClickClose() : void
      {
         var _loc1_:MovieClip = res["mcPanel"];
         if(_loc1_.currentFrame == MORE_EXP_FRAME)
         {
            setMovieClip("mcPanel",ORIGIN_EXP_FRAME);
         }
         else if(_loc1_.currentFrame == MORE_GOLD_FRAME)
         {
            setMovieClip("mcPanel",ORIGIN_GOLD_FRAME);
         }
         else if(_loc1_.currentFrame == MORE_JINDOU_FRAME)
         {
            setMovieClip("mcPanel",ORIGIN_JINDOU_FRAME);
         }
         else
         {
            super.onClickClose();
         }
      }
      
      private function onClickGo(param1:String) : void
      {
         var _loc2_:String = param1.split("_")[1];
         if(SceneManager.getInstance().loadedSceneInfo.sceneName != _loc2_)
         {
            SceneManager.getInstance().loadScene(_loc2_);
         }
      }
      
      private function onClickBuy(param1:String) : void
      {
         var _loc2_:Array = param1.split("_");
         var _loc3_:int = parseInt(_loc2_[1]);
         var _loc4_:int = parseInt(_loc2_[2]);
         InteractUtil.showBuySingleMaterialPanel(_loc3_,_loc4_);
      }
      
      private function onTabChangeFunc(param1:int) : void
      {
         setMovieClip("mcPanel",param1 + 1);
         TipsHelper.addSingleConainerMaterialsTips(res["mcPanel"],true);
      }
      
      private function onClickMoreGold() : void
      {
         setMovieClip("mcPanel",MORE_GOLD_FRAME);
      }
      
      private function onClickMoreExp() : void
      {
         setMovieClip("mcPanel",MORE_EXP_FRAME);
      }
      
      private function onClickMoreJinDou() : void
      {
         setMovieClip("mcPanel",MORE_JINDOU_FRAME);
      }
      
      private function onClickWhatGod() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IBookService,function(param1:IBookService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showCatalogAt(CatalogNames.PET_CATALOG,16,1);
         });
      }
      
      private function onClickShowGift() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IBookService,function(param1:IBookService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showCatalogAt(CatalogNames.PET_CATALOG,14,1);
         });
      }
      
      private function onClickBraveTrial() : void
      {
         ClickEffectHelper.doAuto("btnNewAct_bravetrial_showMainPanel_1_clearAll");
      }
      
      private function onClickSwim() : void
      {
         var sceneMgr:SceneManager = null;
         var onSceneRender:Function = null;
         onSceneRender = function(param1:SceneManagerEvent):void
         {
            sceneMgr.removeEventListener(SceneManagerEvent.SCENE_RENDER,onSceneRender);
            ClickEffectHelper.doAuto("btnNewAct_swimmingpool_showMainPanel");
         };
         var targetScene:String = "goldenbeach";
         sceneMgr = SceneManager.getInstance();
         if(sceneMgr.loadedSceneInfo.sceneName == targetScene)
         {
            ClickEffectHelper.doAuto("btnNewAct_swimmingpool_showMainPanel_clearAll");
            return;
         }
         sceneMgr.addEventListener(SceneManagerEvent.SCENE_RENDER,onSceneRender);
         sceneMgr.loadScene(targetScene);
      }
   }
}

