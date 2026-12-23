// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.utils.getDefinitionByName;
   import mmo.common.ModalDialog;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.region.Translator;
   
   public class VipDialog
   {
      
      public static const CHARGE_VIP:int = 0;
      
      public static const CHARGE_AOBI:int = 1;
      
      public static const TO_BE_VIP:int = 2;
      
      private static const VIP_DIALOG_RES:String = "mmo.common.dialog.VIPDialog_Res";
      
      private static const TRIAL_VIP_DIALOG_RES:String = "mmo.common.dialog.TrialVIPDialog_Res";
      
      public function VipDialog()
      {
         super();
      }
      
      public static function showMessageDialog(param1:String, param2:int, param3:Boolean = false) : void
      {
         getMessageDialog(param1,param2,param3).show();
      }
      
      public static function getMessageDialog(param1:String, param2:int, param3:Boolean) : ModalDialog
      {
         var closeBtn:SimpleButton;
         var confirmBtn:SimpleButton;
         var beVipBtn:SimpleButton;
         var chargeVipBtn:SimpleButton;
         var chargeAobiBtn:SimpleButton;
         var dialog:ModalDialog;
         var panel:Sprite = null;
         var message:String = param1;
         var type:int = param2;
         var isHtmlTxt:Boolean = param3;
         var cls:Class = getDefinitionByName(VIP_DIALOG_RES) as Class;
         panel = new cls() as Sprite;
         var msgTxt:TextField = panel.getChildByName("info") as TextField;
         if(isHtmlTxt)
         {
            msgTxt.htmlText = Translator.translate(message);
         }
         else
         {
            msgTxt.text = Translator.translate(message);
         }
         closeBtn = panel.getChildByName("close") as SimpleButton;
         closeBtn.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            ModalDialogManager.getInstance().removeModalDialog(panel);
         });
         confirmBtn = panel.getChildByName("confirm") as SimpleButton;
         confirmBtn.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            ModalDialogManager.getInstance().removeModalDialog(panel);
         });
         beVipBtn = panel.getChildByName("bevip") as SimpleButton;
         beVipBtn.visible = false;
         chargeVipBtn = panel.getChildByName("chargevip") as SimpleButton;
         chargeVipBtn.visible = false;
         chargeAobiBtn = panel.getChildByName("chargeaobi") as SimpleButton;
         chargeAobiBtn.visible = false;
         switch(type)
         {
            case TO_BE_VIP:
               beVipBtn.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
               {
                  var evt:MouseEvent = param1;
                  ProgressFullSprite.show();
                  ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:Object):void
                  {
                     ProgressFullSprite.close();
                     param1.goToVip();
                  });
               });
               beVipBtn.visible = true;
               break;
            case CHARGE_VIP:
               chargeVipBtn.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
               {
                  var evt:MouseEvent = param1;
                  ProgressFullSprite.show();
                  ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:Object):void
                  {
                     ProgressFullSprite.close();
                     param1.goToVip();
                  });
               });
               chargeVipBtn.visible = true;
               break;
            case CHARGE_AOBI:
            default:
               chargeAobiBtn.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
               {
                  var evt:MouseEvent = param1;
                  ProgressFullSprite.show();
                  ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:Object):void
                  {
                     ProgressFullSprite.close();
                     param1.goToChargeAoCoin();
                  });
               });
               chargeAobiBtn.visible = true;
         }
         dialog = ModalDialog.getCustomDialog(panel);
         return dialog;
      }
      
      public static function showTrialVipMessageDialog(param1:String, param2:Function = null) : void
      {
         getTrialVipMessageDialog(param1,param2).show();
      }
      
      public static function getTrialVipMessageDialog(param1:String, param2:Function) : ModalDialog
      {
         var closeBtn:SimpleButton;
         var confirmBtn:SimpleButton;
         var dialog:ModalDialog;
         var panel:Sprite = null;
         var message:String = param1;
         var confirmCallback:Function = param2;
         var cls:Class = getDefinitionByName(TRIAL_VIP_DIALOG_RES) as Class;
         panel = new cls() as Sprite;
         var msgTxt:TextField = panel.getChildByName("info") as TextField;
         msgTxt.text = message;
         closeBtn = panel.getChildByName("close") as SimpleButton;
         closeBtn.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            ModalDialogManager.getInstance().removeModalDialog(panel);
         });
         confirmBtn = panel.getChildByName("confirm") as SimpleButton;
         confirmBtn.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            ModalDialogManager.getInstance().removeModalDialog(panel);
            if(confirmCallback != null)
            {
               confirmCallback.apply();
            }
         });
         dialog = ModalDialog.getCustomDialog(panel);
         return dialog;
      }
   }
}

