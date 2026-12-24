// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.GObject;
   
   public class GearDisplay2 extends GearBase
   {
      
      public var pages:Array;
      
      public var condition:int;
      
      private var _visible:int;
      
      public function GearDisplay2(param1:GObject)
      {
         super(param1);
      }
      
      override protected function init() : void
      {
         this.pages = null;
      }
      
      public function evaluate(param1:Boolean) : Boolean
      {
         var _loc2_:Boolean = _controller == null || this._visible > 0;
         if(this.condition == 0)
         {
            _loc2_ &&= param1;
         }
         else
         {
            _loc2_ ||= param1;
         }
         return _loc2_;
      }
      
      override public function apply() : void
      {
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

