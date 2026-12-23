// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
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
      public function DialogStrategy()
      {
         
      }
      public function init(param1:*) : void
      {
         
      }
      public function get inited() : Boolean
      {
         return false;
      }
      protected function get setRes() : ISetResPacker
      {
         return null;
      }
      final protected function get res() : *
      {
         return null;
      }
      final protected function close() : void
      {
         
      }
      final protected function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         
      }
      public function dispose() : void
      {
         
      }
   }
}
