// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.GObject;
   import com.fairygui.ObjectPropID;
   
   public class GearFontSize extends GearBase
   {
      
      private var _storage:Object;
      
      private var _default:int;
      
      public function GearFontSize(param1:GObject)
      {
         super(param1);
      }
      
      override protected function init() : void
      {
         this._default = _owner.getProp(ObjectPropID.FontSize);
         this._storage = {};
      }
      
      override protected function addStatus(param1:String, param2:String) : void
      {
         if(param1 == null)
         {
            this._default = parseInt(param2);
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
            _owner.setProp(ObjectPropID.FontSize,int(_loc1_));
         }
         else
         {
            _owner.setProp(ObjectPropID.FontSize,this._default);
         }
         _owner._gearLocked = false;
      }
      
      override public function updateState() : void
      {
         this._storage[_controller.selectedPageId] = _owner.text;
      }
   }
}

