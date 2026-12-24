// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.GObject;
   import com.fairygui.ObjectPropID;
   
   public class GearAnimation extends GearBase
   {
      
      private var _storage:Object;
      
      private var _default:GearAnimationValue;
      
      public function GearAnimation(param1:GObject)
      {
         super(param1);
      }
      
      override protected function init() : void
      {
         this._default = new GearAnimationValue(_owner.getProp(ObjectPropID.Playing),_owner.getProp(ObjectPropID.Frame));
         this._storage = {};
      }
      
      override protected function addStatus(param1:String, param2:String) : void
      {
         var _loc3_:GearAnimationValue = null;
         if(param2 == "-" || param2.length == 0)
         {
            return;
         }
         if(param1 == null)
         {
            _loc3_ = this._default;
         }
         else
         {
            _loc3_ = new GearAnimationValue();
            this._storage[param1] = _loc3_;
         }
         var _loc4_:Array = param2.split(",");
         _loc3_.frame = int(_loc4_[0]);
         _loc3_.playing = _loc4_[1] == "p";
      }
      
      override public function apply() : void
      {
         _owner._gearLocked = true;
         var _loc1_:GearAnimationValue = this._storage[_controller.selectedPageId];
         if(!_loc1_)
         {
            _loc1_ = this._default;
         }
         _owner.setProp(ObjectPropID.Playing,_loc1_.playing);
         _owner.setProp(ObjectPropID.Frame,_loc1_.frame);
         _owner._gearLocked = false;
      }
      
      override public function updateState() : void
      {
         var _loc1_:GearAnimationValue = this._storage[_controller.selectedPageId];
         if(!_loc1_)
         {
            _loc1_ = new GearAnimationValue();
            this._storage[_controller.selectedPageId] = _loc1_;
         }
         _loc1_.playing = _owner.getProp(ObjectPropID.Playing);
         _loc1_.frame = _owner.getProp(ObjectPropID.Frame);
      }
   }
}

class GearAnimationValue
{
   
   public var playing:Boolean;
   
   public var frame:int;
   
   public function GearAnimationValue(param1:Boolean = true, param2:int = 0)
   {
      super();
      this.playing = param1;
      this.frame = param2;
   }
}
