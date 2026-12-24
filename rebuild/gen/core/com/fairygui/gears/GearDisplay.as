// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.GObject;
   
   public class GearDisplay extends GearBase
   {
      
      public var pages:Array;
      
      private var _visible:int;
      
      private var _displayLockToken:uint;
      
      public function GearDisplay(param1:GObject)
      {
         super(param1);
         this._displayLockToken = 1;
      }
      
      override protected function init() : void
      {
         this.pages = null;
      }
      
      public function addLock() : uint
      {
         ++this._visible;
         return this._displayLockToken;
      }
      
      public function releaseLock(param1:uint) : void
      {
         if(param1 == this._displayLockToken)
         {
            --this._visible;
         }
      }
      
      public function get connected() : Boolean
      {
         return _controller == null || this._visible > 0;
      }
      
      override public function apply() : void
      {
         ++this._displayLockToken;
         if(this._displayLockToken == 0)
         {
            this._displayLockToken = 1;
         }
         if(this.pages == null || this.pages.length == 0 || this.pages.indexOf(_controller.selectedPageId) != -1)
         {
            this._visible = 1;
         }
         else
         {
            this._visible = 0;
         }
      }
   }
}

