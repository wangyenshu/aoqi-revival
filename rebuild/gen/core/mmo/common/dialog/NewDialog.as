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
   
   public class NewDialog
   {
      
      private static const SUCC_ICON_RES:String = "mmo.common.dialog.Icon_Succeed_Res";
      
      private static const FAIL_ICON_RES:String = "mmo.common.dialog.Icon_Fail_Res";
      
      private static const MESSAGE_DIALOG_ICON_RES:String = "mmo.common.dialog.MessageDialog_Icon_Res";
      
      private static const CONFIRM_DIALOG_ICON_RES:String = "mmo.common.dialog.ConfirmDialog_Icon_Res";
      
      private static const CONFRIM_DIALOG_RES:String = "mmo.common.dialog.ConfirmDialog_Res";
      
      private static const DEFAULT_NOT_ENOUGTH_GOLD_MSG:String = "你的金币不够哦！";
      
      public function NewDialog()
      {
         super();
      }
      
      public static function getMessageDialog(param1:String, param2:Function = null, param3:Object = null, param4:DisplayObject = null) : ModalDialog
      {
         if(param4 == null)
         {
            param4 = createInstance(SUCC_ICON_RES);
         }
         var _loc5_:Sprite = InstanceUtil.getInstance(MESSAGE_DIALOG_ICON_RES,ApplicationDomain.currentDomain);
         var _loc6_:Sprite = new MessageDialog_Icon_Panel(_loc5_,param1,param4) as Sprite;
         var _loc7_:ModalDialog = ModalDialog.getCustomDialog(_loc6_);
         if(param2 != null)
         {
            param2.apply(param3,[_loc7_]);
         }
         return _loc7_;
      }
      
      public static function getDialog(param1:String, param2:* = null, param3:Boolean = false) : ModalDialog
      {
         if(!param3)
         {
            return getMessageDialog(param1,null,null,param2);
         }
         return getCofirmDialog(param1,null,null,param2);
      }
      
      private static function createInstance(param1:String) : DisplayObject
      {
         var _loc2_:Class = getDefinitionByName(param1) as Class;
         return DisplayObject(new _loc2_());
      }
      
      public static function showMessage(param1:String, param2:DisplayObject = null) : void
      {
         getMessageDialog(param1,null,null,param2).show();
      }
      
      public static function showSucceedMessage(param1:String) : void
      {
         showMessage(param1);
      }
      
      public static function showFailMessage(param1:String) : void
      {
         showMessage(param1,createInstance(FAIL_ICON_RES));
      }
      
      public static function showNotEnoughDiamondDialog(param1:int = -1, param2:int = 1) : void
      {
         var _loc3_:NotEnoughDiamondDialog = new NotEnoughDiamondDialog();
         _loc3_.showDialog(null,param1,param2);
      }
      
      public static function showNotEnoughGoldDialog(param1:String = "你的金币不够哦！", param2:int = -1) : void
      {
         new NotEnoughGoldCoinDialog().show(ApplicationDomain.currentDomain);
      }
      
      public static function getCofirmDialog(param1:String, param2:Function = null, param3:Object = null, param4:DisplayObject = null) : ModalDialog
      {
         var _loc5_:Sprite = null;
         var _loc6_:Sprite = null;
         if(param4 == null)
         {
            _loc6_ = InstanceUtil.getInstance(CONFRIM_DIALOG_RES,ApplicationDomain.currentDomain);
            _loc5_ = new ConfirmDialog_Panel(_loc6_,param1) as Sprite;
         }
         else
         {
            _loc6_ = InstanceUtil.getInstance(CONFIRM_DIALOG_ICON_RES,ApplicationDomain.currentDomain);
            _loc5_ = new ConfirmDialog_Icon_Panel(_loc6_,param1,param4) as Sprite;
         }
         var _loc7_:ModalDialog = ModalDialog.getCustomDialog(_loc5_);
         if(param2 != null)
         {
            param2.apply(param3,[_loc7_]);
         }
         return _loc7_;
      }
      
      public static function getCustomDialog(param1:Sprite = null) : ModalDialog
      {
         return ModalDialog.getCustomDialog(param1);
      }
      
      private static function compileMe() : void
      {
         var _loc1_:MessageDialog_Icon = null;
         var _loc2_:MessageDialog = null;
         var _loc3_:Icon_Fail = null;
         var _loc4_:Icon_Succeed = null;
         var _loc5_:ConfirmDialog_Icon = null;
         var _loc6_:ConfirmDialog = null;
      }
   }
}

