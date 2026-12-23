// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.util.emulator
{
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.event.GTouchEvent;
   import mmo.common.CommonUtil;

   public class PageEmulator extends SpriteEmulator
   {
      public var renderHandler:Function;
      public var selectHandler:Function;
      public var pageRefreshHandler:Function;
      protected var _array:Array;
      public function PageEmulator(param1:GComponent, param2:int = 0)
      {
         super(param1);
      }
      override public function set source(param1:*) : void
      {
         
      }
      public function get selectionMode() : int
      {
         return 0;
      }
      public function get currentPage() : int
      {
         return 0;
      }
      public function get childrenLength() : int
      {
         return 0;
      }
      public function set selectionMode(param1:int) : void
      {
         
      }
      public function get length() : int
      {
         return 0;
      }
      public function get array() : Array
      {
         return null;
      }
      public function set array(param1:Array) : void
      {
         
      }
      public function get selectedIndex() : int
      {
         return 0;
      }
      public function set selectedIndex(param1:int) : void
      {
         
      }
      public function addSelection(param1:int) : void
      {
         
      }
      public function clearSelection() : void
      {
         
      }
      public function getCell(param1:int) : GObject
      {
         return null;
      }
      public function getItem(param1:int) : *
      {
         return null;
      }
      public function refreshPage() : void
      {
         
      }
   }
}
