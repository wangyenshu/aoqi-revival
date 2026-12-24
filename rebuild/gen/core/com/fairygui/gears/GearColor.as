// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.GObject;
   import com.fairygui.ObjectPropID;
   import com.fairygui.UIPackage;
   import com.fairygui.tween.GTween;
   import com.fairygui.tween.GTweener;
   import com.fairygui.utils.ToolSet;
   
   public class GearColor extends GearBase
   {
      
      private var _storage:Object;
      
      private var _default:GearColorValue;
      
      public function GearColor(param1:GObject)
      {
         super(param1);
      }
      
      override protected function init() : void
      {
         this._default = new GearColorValue(_owner.getProp(ObjectPropID.Color),_owner.getProp(ObjectPropID.OutlineColor));
         this._storage = {};
      }
      
      override protected function addStatus(param1:String, param2:String) : void
      {
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         if(param2 == "-" || param2.length == 0)
         {
            return;
         }
         var _loc3_:int = param2.indexOf(",");
         if(_loc3_ == -1)
         {
            _loc4_ = ToolSet.convertFromHtmlColor(param2);
            _loc5_ = 4278190080;
         }
         else
         {
            _loc4_ = ToolSet.convertFromHtmlColor(param2.substr(0,_loc3_));
            _loc5_ = ToolSet.convertFromHtmlColor(param2.substr(_loc3_ + 1));
         }
         if(param1 == null)
         {
            this._default.color = _loc4_;
            this._default.strokeColor = _loc5_;
         }
         else
         {
            this._storage[param1] = new GearColorValue(_loc4_,_loc5_);
         }
      }
      
      override public function apply() : void
      {
         var _loc2_:uint = 0;
         var _loc1_:GearColorValue = this._storage[_controller.selectedPageId];
         if(!_loc1_)
         {
            _loc1_ = this._default;
         }
         if(_tweenConfig != null && _tweenConfig.tween && !UIPackage._constructing && !disableAllTweenEffect)
         {
            if(_loc1_.strokeColor != 4278190080)
            {
               _owner._gearLocked = true;
               _owner.setProp(ObjectPropID.OutlineColor,_loc1_.strokeColor);
               _owner._gearLocked = false;
            }
            if(_tweenConfig._tweener != null)
            {
               if(_tweenConfig._tweener.endValue.color == _loc1_.color)
               {
                  return;
               }
               _tweenConfig._tweener.kill(true);
               _tweenConfig._tweener = null;
            }
            _loc2_ = _owner.getProp(ObjectPropID.Color);
            if(_loc2_ != _loc1_.color)
            {
               if(_owner.checkGearController(0,_controller))
               {
                  _tweenConfig._displayLockToken = _owner.addDisplayLock();
               }
               _tweenConfig._tweener = GTween.toColor(_loc2_,_loc1_.color,_tweenConfig.duration).setDelay(_tweenConfig.delay).setEase(_tweenConfig.easeType).setTarget(this).onUpdate(this.__tweenUpdate).onComplete(this.__tweenComplete);
            }
         }
         else
         {
            _owner._gearLocked = true;
            _owner.setProp(ObjectPropID.Color,_loc1_.color);
            if(_loc1_.strokeColor != 4278190080)
            {
               _owner.setProp(ObjectPropID.OutlineColor,_loc1_.strokeColor);
            }
            _owner._gearLocked = false;
         }
      }
      
      private function __tweenUpdate(param1:GTweener) : void
      {
         _owner._gearLocked = true;
         _owner.setProp(ObjectPropID.Color,param1.value.color);
         _owner._gearLocked = false;
      }
      
      private function __tweenComplete() : void
      {
         if(_tweenConfig._displayLockToken != 0)
         {
            _owner.releaseDisplayLock(_tweenConfig._displayLockToken);
            _tweenConfig._displayLockToken = 0;
         }
         _tweenConfig._tweener = null;
      }
      
      override public function updateState() : void
      {
         var _loc1_:GearColorValue = this._storage[_controller.selectedPageId];
         if(!_loc1_)
         {
            _loc1_ = new GearColorValue();
            this._storage[_controller.selectedPageId] = _loc1_;
         }
         _loc1_.color = _owner.getProp(ObjectPropID.Color);
         _loc1_.strokeColor = _owner.getProp(ObjectPropID.OutlineColor);
      }
   }
}

class GearColorValue
{
   
   public var color:uint;
   
   public var strokeColor:uint;
   
   public function GearColorValue(param1:uint = 0, param2:uint = 0)
   {
      super();
      this.color = param1;
      this.strokeColor = param2;
   }
}
