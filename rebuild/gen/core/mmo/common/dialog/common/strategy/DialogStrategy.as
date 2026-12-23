// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import com.fairygui.GComponent;
   import flash.display.DisplayObject;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IDispose;
   
   public class DialogStrategy implements IDispose
   {
      
      protected var _dialogBase:*;
      
      private var _inited:Boolean;
      
      private var _setRes:ISetResPacker;
      
      public function DialogStrategy()
      {
         super();
      }
      
      public function init(param1:*) : void
      {
         if(this.inited)
         {
            return;
         }
         this._dialogBase = param1;
         this._inited = true;
         if(this.res is DisplayObject)
         {
            this._setRes = new SetResPacker(this.res as DisplayObject);
         }
         else if(this.res is GComponent)
         {
            this._setRes = new SetGResPacker(this.res as GComponent);
         }
      }
      
      public function get inited() : Boolean
      {
         return this._inited;
      }
      
      protected function get setRes() : ISetResPacker
      {
         return this._setRes;
      }
      
      final protected function get res() : *
      {
         var _loc1_:* = undefined;
         if(Boolean(this._dialogBase.hasOwnProperty("res")))
         {
            _loc1_ = this._dialogBase["res"];
         }
         else if(Boolean(this._dialogBase.hasOwnProperty("dialogRes")))
         {
            _loc1_ = this._dialogBase["dialogRes"];
         }
         else
         {
            _loc1_ = this._dialogBase;
         }
         return _loc1_;
      }
      
      final protected function close() : void
      {
         if(Boolean(this._dialogBase.hasOwnProperty("close")))
         {
            this._dialogBase["close"].apply();
         }
         else if(this._dialogBase is DisplayObject)
         {
            if(this._dialogBase.parent is AQPanel)
            {
               (this._dialogBase.parent as AQPanel).close();
            }
            else if(!this.try2removeDialog(this._dialogBase))
            {
               !this.try2removeDialog(this.res);
            }
         }
         else if(this._dialogBase is GComponent)
         {
            if(this._dialogBase.parent is AQGPanel)
            {
               (this._dialogBase.parent as AQGPanel).close();
            }
         }
         else
         {
            this.try2removeDialog(this.res);
         }
      }
      
      private function try2removeDialog(param1:DisplayObject) : Boolean
      {
         var _loc2_:Boolean = false;
         _loc2_ = ModalDialogManager.getInstance().removeModalDialog(param1);
         if(!_loc2_ && param1.stage != null && param1.parent == param1.stage)
         {
            param1.parent.removeChild(param1);
            _loc2_ = true;
         }
         return _loc2_;
      }
      
      final protected function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      public function dispose() : void
      {
      }
   }
}

