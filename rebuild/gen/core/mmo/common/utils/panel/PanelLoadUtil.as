// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.loader.LoadResUtil;
   
   public class PanelLoadUtil
   {
      
      public function PanelLoadUtil()
      {
         super();
      }
      
      public static function showDlgDirect(param1:String, param2:String, param3:Function = null, param4:Function = null) : void
      {
         var showRes:Function = null;
         var fileUrl:String = param1;
         var clsStr:String = param2;
         var okCallback:Function = param3;
         var cancelCallback:Function = param4;
         showRes = function(param1:MovieClip):void
         {
            NewDialogWithCallback.showCustomDialog(param1,okCallback,cancelCallback);
         };
         LoadResUtil.downloadTempResHelper(fileUrl,clsStr,showRes);
      }
      
      public static function showDlgByIndex(param1:int, param2:String, param3:String, param4:Function = null, param5:Function = null) : void
      {
         var showRes:Function = null;
         var index:int = param1;
         var fileUrl:String = param2;
         var clsStr:String = param3;
         var okCallback:Function = param4;
         var cancelCallback:Function = param5;
         showRes = function(param1:MovieClip):void
         {
            param1.gotoAndStop(index);
            NewDialogWithCallback.showCustomDialog(param1,okCallback,cancelCallback);
         };
         LoadResUtil.downloadTempResHelper(fileUrl,clsStr,showRes);
      }
      
      public static function showDlgWithTip(param1:String, param2:String, param3:String, param4:Function = null, param5:Function = null) : void
      {
         var showRes:Function = null;
         var tips:String = param1;
         var fileUrl:String = param2;
         var clsStr:String = param3;
         var okCallback:Function = param4;
         var cancelCallback:Function = param5;
         showRes = function(param1:MovieClip):void
         {
            TextField(param1["txtTips"]).text = tips;
            NewDialogWithCallback.showCustomDialog(param1,okCallback,cancelCallback);
         };
         LoadResUtil.downloadTempResHelper(fileUrl,clsStr,showRes);
      }
   }
}

