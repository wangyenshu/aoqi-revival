// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.helper
{
   import flash.display.Sprite;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IDispose;
   
   public class ClickPanelProxy extends Sprite implements IDispose
   {
      
      public static const DEFAULT_CLOSE:String = "btnClose";
      
      private var _helper:ClickHelper;
      
      private var _hitAndClose:Boolean;
      
      public function ClickPanelProxy(param1:Sprite, param2:Boolean = false, param3:Boolean = false)
      {
         super();
         this.addChild(param1);
         this._helper = new ClickHelper(this);
         this._helper.addEventListener(ClickHelper.ON_HIT_REGISTER,this.onHited);
         this.regClickFunc(DEFAULT_CLOSE,this.close,this);
         this._hitAndClose = param3;
         if(param2)
         {
            this.show();
         }
      }
      
      public function show() : void
      {
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this);
      }
      
      public function regClickFunc(param1:String, param2:Function, param3:* = null, param4:Array = null) : *
      {
         this._helper.regClickFunc(param1,param2,param3,param4);
      }
      
      public function regRegexFunc(param1:*, param2:Function, param3:* = null, param4:Array = null) : *
      {
         this._helper.regRegexFunc(param1,param2,param3,param4);
      }
      
      public function dispose() : void
      {
         this._helper.removeEventListener(ClickHelper.ON_HIT_REGISTER,this.onHited);
         this._helper = null;
      }
      
      public function close() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this);
      }
      
      private function onHited(param1:CommonEvent) : void
      {
         var _loc2_:String = String(param1.params);
         if(this._hitAndClose && _loc2_ != DEFAULT_CLOSE)
         {
            this.close();
         }
      }
   }
}

