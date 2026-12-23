// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.aoqi.component.tab
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.utils.dt.ClickMap;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.play.dialog.InteractUtil;
   import mmo.util.component.tabhost.*;

   public class NewTabHost extends EventDispatcher
   {
      protected var _setRes:ISetResPacker;
      public var onClickMcCheck:Function = null;
      public function NewTabHost(param1:*, param2:int, param3:int = 0, param4:Function = null, param5:Function = null)
      {
         super();
      }
      protected function initClickMap(param1:Object) : void
      {
         
      }
      public function getClickHelper() : ClickHelper
      {
         return null;
      }
      public function setSelected(param1:int, param2:Boolean = false) : void
      {
         
      }
      protected function setSelectedP(param1:int, param2:Boolean, param3:Boolean = false) : void
      {
         
      }
      protected function updateRes(param1:int, param2:Boolean) : void
      {
         
      }
      public function getSelected() : int
      {
         return 0;
      }
      public function setAnyThing(param1:Object) : void
      {
         
      }
   }
}
