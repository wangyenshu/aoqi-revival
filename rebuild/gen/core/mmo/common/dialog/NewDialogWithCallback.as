// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.InstanceUtil;
   import mmo.common.ModalDialog;
   import mmo.common.dialog.custom.ConfirmDialog_Icon_Panel;
   import mmo.common.dialog.custom.ConfirmDialog_Panel;
   import mmo.common.dialog.custom.MessageDialog_Icon_Panel;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.play.globalfunctions.forSvc;
   
   public class NewDialogWithCallback
   {
      
      private static const SUCC_ICON_RES:String = "mmo.common.dialog.Icon_Succeed_Res";
      
      private static const FAIL_ICON_RES:String = "mmo.common.dialog.Icon_Fail_Res";
      
      private static const MESSAGE_DIALOG_ICON_RES:String = "mmo.common.dialog.MessageDialog_Icon_Res";
      
      private static const CONFIRM_DIALOG_ICON_RES:String = "mmo.common.dialog.ConfirmDialog_Icon_Res";
      
      private static const CONFRIM_DIALOG_RES:String = "mmo.common.dialog.ConfirmDialog_Res";
      
      private static const CHALLENGE_STRATEGIES_RES:String = "mmo.common.dialog.ChallengeStrategies_Res";
      
      private static const DEFAULT_NOT_ENOUGTH_GOLD_MSG:String = "你的金币不够哦！";
      
      public function NewDialogWithCallback()
      {
         super();
      }
      
      public static function showSucceedMessage(param1:String, param2:Function = null, param3:Boolean = true) : void
      {
         showMessage(param1,param2,SUCC_ICON_RES,param3);
      }
      
      public static function showFailMessage(param1:String, param2:Function = null, param3:Boolean = true) : void
      {
         showMessage(param1,param2,FAIL_ICON_RES,param3);
      }
      
      public static function showComfirmDialog(param1:String, param2:Function = null, param3:Function = null) : void
      {
         getCofirmDialog(param1,param2,param3).show();
      }
      
      public static function showComfirmDialog_Succeed(param1:String, param2:Function = null, param3:Function = null) : void
      {
         getCofirmDialog(param1,param2,param3,createInstance(SUCC_ICON_RES)).show();
      }
      
      public static function showComfirmDialog_Fail(param1:String, param2:Function = null, param3:Function = null) : void
      {
         getCofirmDialog(param1,param2,param3,createInstance(FAIL_ICON_RES)).show();
      }
      
      public static function showCustomDialog(param1:Sprite, param2:Function = null, param3:Function = null) : ModalDialog
      {
         var _loc4_:CustomDialogPacktor = new CustomDialogPacktor(param1,param2,param3);
         return _loc4_.modalDialog;
      }
      
      public static function showCustomDiamondsDlg(param1:Sprite, param2:int, param3:Function, param4:Function = null, param5:Function = null) : void
      {
         var _loc6_:CustomDialogPacktor = new CustomDialogPacktor(param1,param4,param5);
         _loc6_.ininDiamondInfo(param2,param3,false);
      }
      
      public static function showCustomDiamondsDlgExt(param1:Sprite, param2:int, param3:Function = null, param4:Function = null) : void
      {
         var _loc5_:CustomDialogPacktor = new CustomDialogPacktor(param1,param3,param4);
         _loc5_.ininDiamondInfo(param2,param3,true);
      }
      
      public static function showNotEnoughDiamondDialog(param1:Function, param2:int = -1, param3:int = 1) : void
      {
         var _loc4_:NotEnoughDiamondDialog = new NotEnoughDiamondDialog();
         _loc4_.showDialog(param1,param2,param3);
      }
      
      public static function showNotEnoughGoldDialog(param1:Function = null, param2:String = null, param3:int = -1, param4:Boolean = true) : void
      {
         if(param2 == null)
         {
            param2 = DEFAULT_NOT_ENOUGTH_GOLD_MSG;
         }
         new NotEnoughGoldCoinDialog(param1,param4).show(ApplicationDomain.currentDomain);
      }
      
      private static function showMessage(param1:String, param2:Function, param3:String, param4:Boolean = true) : void
      {
         getMessageDialog(param1,param2,createInstance(param3),param4).show();
      }
      
      private static function createInstance(param1:String) : DisplayObject
      {
         var _loc2_:Class = getDefinitionByName(param1) as Class;
         return DisplayObject(new _loc2_());
      }
      
      private static function getMessageDialog(param1:String, param2:Function = null, param3:DisplayObject = null, param4:Boolean = true) : ModalDialog
      {
         var _loc5_:Sprite = InstanceUtil.getInstance(MESSAGE_DIALOG_ICON_RES,ApplicationDomain.currentDomain);
         var _loc6_:Function = null;
         if(param4)
         {
            _loc6_ = param2;
         }
         var _loc7_:Sprite = new MessageDialog_Icon_Panel(_loc5_,param1,param3,param2,_loc6_) as Sprite;
         return ModalDialog.getCustomDialog(_loc7_);
      }
      
      private static function getCofirmDialog(param1:String, param2:Function = null, param3:Function = null, param4:DisplayObject = null) : ModalDialog
      {
         var _loc5_:Sprite = null;
         var _loc6_:Sprite = null;
         if(param4 == null)
         {
            _loc6_ = InstanceUtil.getInstance(CONFRIM_DIALOG_RES,ApplicationDomain.currentDomain);
            _loc5_ = new ConfirmDialog_Panel(_loc6_,param1,param2,param3) as Sprite;
         }
         else
         {
            _loc6_ = InstanceUtil.getInstance(CONFIRM_DIALOG_ICON_RES,ApplicationDomain.currentDomain);
            _loc5_ = new ConfirmDialog_Icon_Panel(_loc6_,param1,param4,param2,param3) as Sprite;
         }
         return ModalDialog.getCustomDialog(_loc5_);
      }
      
      public static function showChallengeStrategiesPanel(param1:String, param2:Function = null, param3:Function = null) : ModalDialog
      {
         var link:String = param1;
         var confirm:Function = param2;
         var cancel:Function = param3;
         var dialogClass:Class = getDefinitionByName(CHALLENGE_STRATEGIES_RES) as Class;
         var cdp:CustomDialogPacktor = new CustomDialogPacktor(new dialogClass(),function():void
         {
            forSvc(INavigateService,function(param1:INavigateService):*
            {
               param1.goToUrl("",link);
               if(confirm != null)
               {
                  confirm();
               }
            });
         },cancel);
         return cdp.modalDialog;
      }
   }
}

