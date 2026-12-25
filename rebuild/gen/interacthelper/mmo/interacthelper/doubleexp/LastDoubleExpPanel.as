// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.doubleexp
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.DateUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.interfaces.IShowPanel;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.family.IFamilyService;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.dialog.InteractDialogBase;
   
   public class LastDoubleExpPanel extends InteractDialogBase
   {
      
      private static const RES_FILE_URL:String = "interact/lastdoubleexp_res";
      
      private static const RES_CLS:String = "mmo.interacthelper.lastdoubleexp.LastDoubleExpPanel_Res";
      
      private static const Buy_Materials:Array = [46,61];
      
      private var _btnHowTo:SimpleButton;
      
      private var callback:Function;
      
      private var mcDoiuble:MovieClip;
      
      public function LastDoubleExpPanel(param1:Function)
      {
         this.callback = param1;
         super(RES_FILE_URL,RES_CLS);
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         super.initComponent(param1);
         this._btnHowTo = _res["btnHowTo"] as SimpleButton;
         this.mcDoiuble = _res["mcDouble"] as MovieClip;
         var _loc2_:Date = DateUtil.getServerTime();
         if(_loc2_.month == 9 && _loc2_.date == 1)
         {
            this.mcDoiuble.gotoAndStop(2);
         }
         else
         {
            this.mcDoiuble.gotoAndStop(1);
         }
      }
      
      override protected function addLisenters() : void
      {
         super.addLisenters();
         this._btnHowTo.addEventListener(MouseEvent.CLICK,this.onClickHowTo);
      }
      
      override protected function removeLisenters() : void
      {
         super.removeLisenters();
         this._btnHowTo.removeEventListener(MouseEvent.CLICK,this.onClickHowTo);
      }
      
      private function onClickHowTo(param1:MouseEvent) : void
      {
         var e:MouseEvent = param1;
         ProgressFullSprite.show();
         ResScheduler.getResource("aoqiguideres/aoqiguidehow9",function(param1:Sprite):*
         {
            ProgressFullSprite.close();
            var _loc2_:SimpleButton = param1.getChildByName("btnFamily") as SimpleButton;
            var _loc3_:SimpleButton = param1.getChildByName("btnToBeVIP") as SimpleButton;
            var _loc4_:SimpleButton = param1.getChildByName("btnShop") as SimpleButton;
            _loc2_.addEventListener(MouseEvent.CLICK,onClickFamily);
            _loc3_.addEventListener(MouseEvent.CLICK,onToBeVip);
            _loc4_.addEventListener(MouseEvent.CLICK,onShop);
            NewDialogWithCallback.showCustomDialog(param1);
         },"mmo.aoqiguide.HowToUseUpGradePanel_res");
      }
      
      private function onClickFamily(param1:MouseEvent) : void
      {
         var _loc2_:IFamilyService = ServiceContainer.getService(IFamilyService) as IFamilyService;
         _loc2_.showJoinFamily();
      }
      
      private function onToBeVip(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.goToVip();
         });
      }
      
      private function onShop(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         ProgressFullSprite.show();
         ServiceContainer.tryGetService("RmbShoppingMallService",function(param1:IShowPanel, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showPanel();
         });
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(this.callback != null)
         {
            this.callback.apply();
            this.callback = null;
         }
      }
   }
}

