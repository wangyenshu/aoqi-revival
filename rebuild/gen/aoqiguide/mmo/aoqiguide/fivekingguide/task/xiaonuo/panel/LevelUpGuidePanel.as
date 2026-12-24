// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.fivekingguide.task.xiaonuo.panel
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IShowPanel;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.LoadingSpriteType;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.play.dialog.InteractDialogBase;
   
   public class LevelUpGuidePanel extends InteractDialogBase
   {
      
      private static const fileUrl:String = "aoqiguide/fivekingguide/xiaonuo/xiaonuo_res";
      
      private static const clsStr:String = "mmo.fivekingguide.xiaonuo.LevelUpGuide";
      
      private var _type:int;
      
      public function LevelUpGuidePanel(param1:int)
      {
         this._type = param1;
         super(fileUrl,clsStr);
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFunc("btn_exchangeDiamond",this.onClickExchange);
         _clickHelper.regClickFunc("btnShouChong",this.onShouChongClick);
         this.regArrowBtns();
      }
      
      private function onClickExchange() : void
      {
         var tmpDomain:ApplicationDomain = null;
         var cl:CustomLoader = null;
         var onGameLoaded:Function = null;
         if(this._type == 0)
         {
            tmpDomain = ApplicationDomainGetter.getTempDomain();
            cl = new CustomLoader(ResPriority.HIGH,true,tmpDomain);
            onGameLoaded = function(param1:CustomLoaderEvent):*
            {
               var _loc2_:Class = tmpDomain.getDefinition("mmo.aoqiguide.fivekingguide.pay.limitlvup.LimitLvUpManager") as Class;
               var _loc3_:IShowPanel = new _loc2_() as IShowPanel;
               IShowPanel(_loc3_).showPanel();
            };
            cl.addEventListener(CustomLoaderEvent.onLoadCompleted,onGameLoaded);
            cl.load(["aoqiguide/pay/limitlvup_res"],LoadingSpriteType.DIALOG_WITHOUT_CANCLE,true,"正在加载...");
         }
         else
         {
            this.showUltraPower();
         }
      }
      
      private function showUltraPower() : void
      {
         var tmpDomain:ApplicationDomain = null;
         tmpDomain = ApplicationDomainGetter.getTempDomain();
         var cl:CustomLoader = new CustomLoader(ResPriority.HIGH,true,tmpDomain);
         var onGameLoaded:Function = function(param1:CustomLoaderEvent):*
         {
            var _loc2_:Class = tmpDomain.getDefinition("mmo.aoqiguide.fivekingguide.pay.ultrapower.UltraPowerManager") as Class;
            var _loc3_:IShowPanel = new _loc2_() as IShowPanel;
            IShowPanel(_loc3_).showPanel();
         };
         cl.addEventListener(CustomLoaderEvent.onLoadCompleted,onGameLoaded);
         cl.load(["aoqiguide/pay/ultrapower_res"],LoadingSpriteType.DIALOG_WITHOUT_CANCLE,true,"正在加载...");
      }
      
      private function onShouChongClick() : void
      {
         var _loc1_:ICommonHud = ServiceContainer.getService(ICommonHud);
         _loc1_.showHudPanel("shouchonghud");
      }
   }
}

