// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.GObject;
   
   public class GearText extends GearBase
   {
      
      private var _storage:Object;
      
      private var _default:String;
      
      public function GearText(param1:GObject)
      {
         super(param1);
      }
      
      override protected function init() : void
      {
         this._default = _owner.text;
         this._storage = {};
      }
      
      override protected function addStatus(param1:String, param2:String) : void
      {
         if(param1 == null)
         {
            this._default = param2;
         }
         else
         {
            this._storage[param1] = param2;
         }
      }
      
      override public function apply() : void
      {
         _owner._gearLocked = true;
         var _loc1_:* = this._storage[_controller.selectedPageId];
         if(_loc1_ != undefined)
         {
            _owner.text = String(_loc1_);
         }
         else
         {
            _owner.text = this._default;
         }
         _owner._gearLocked = false;
      }
      
      override public function updateState() : void
      {
         this._storage[_controller.selectedPageId] = _owner.text;
      }
   }
}

