// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.GObject;
   import com.fairygui.UIPackage;
   import com.fairygui.tween.GTween;
   import com.fairygui.tween.GTweener;
   
   public class GearSize extends GearBase
   {
      
      private var _storage:Object;
      
      private var _default:GearSizeValue;
      
      public function GearSize(param1:GObject)
      {
         super(param1);
      }
      
      override protected function init() : void
      {
         this._default = new GearSizeValue(_owner.width,_owner.height,_owner.scaleX,_owner.scaleY);
         this._storage = {};
      }
      
      override protected function addStatus(param1:String, param2:String) : void
      {
         var _loc4_:GearSizeValue = null;
         if(param2 == "-" || param2.length == 0)
         {
            return;
         }
         var _loc3_:Array = param2.split(",");
         if(param1 == null)
         {
            _loc4_ = this._default;
         }
         else
         {
            _loc4_ = new GearSizeValue();
            this._storage[param1] = _loc4_;
         }
         _loc4_.width = parseInt(_loc3_[0]);
         _loc4_.height = parseInt(_loc3_[1]);
         if(_loc3_.length > 2)
         {
            _loc4_.scaleX = parseFloat(_loc3_[2]);
            _loc4_.scaleY = parseFloat(_loc3_[3]);
         }
      }
      
      override public function apply() : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:Boolean = false;
         var _loc1_:GearSizeValue = this._storage[_controller.selectedPageId];
         if(!_loc1_)
         {
            _loc1_ = this._default;
         }
         if(_tweenConfig != null && _tweenConfig.tween && !UIPackage._constructing && !disableAllTweenEffect)
         {
            if(_tweenConfig._tweener != null)
            {
               if(!(_tweenConfig._tweener.endValue.x != _loc1_.width || _tweenConfig._tweener.endValue.y != _loc1_.height || _tweenConfig._tweener.endValue.z != _loc1_.scaleX || _tweenConfig._tweener.endValue.w != _loc1_.scaleY))
               {
                  return;
               }
               _tweenConfig._tweener.kill(true);
               _tweenConfig._tweener = null;
            }
            _loc2_ = _loc1_.width != _owner.width || _loc1_.height != _owner.height;
            _loc3_ = _loc1_.scaleX != _owner.scaleX || _loc1_.scaleY != _owner.scaleY;
            if(_loc2_ || _loc3_)
            {
               if(_owner.checkGearController(0,_controller))
               {
                  _tweenConfig._displayLockToken = _owner.addDisplayLock();
               }
               _tweenConfig._tweener = GTween.to4(_owner.width,_owner.height,_owner.scaleX,_owner.scaleY,_loc1_.width,_loc1_.height,_loc1_.scaleX,_loc1_.scaleY,_tweenConfig.duration).setDelay(_tweenConfig.delay).setEase(_tweenConfig.easeType).setUserData((_loc2_ ? 1 : 0) + (_loc3_ ? 2 : 0)).setTarget(this).onUpdate(this.__tweenUpdate).onComplete(this.__tweenComplete);
            }
         }
         else
         {
            _owner._gearLocked = true;
            _owner.setSize(_loc1_.width,_loc1_.height,_owner.checkGearController(1,_controller));
            _owner.setScale(_loc1_.scaleX,_loc1_.scaleY);
            _owner._gearLocked = false;
         }
      }
      
      private function __tweenUpdate(param1:GTweener) : void
      {
         var _loc2_:int = int(param1.userData);
         _owner._gearLocked = true;
         if((_loc2_ & 1) != 0)
         {
            _owner.setSize(param1.value.x,param1.value.y,_owner.checkGearController(1,_controller));
         }
         if((_loc2_ & 2) != 0)
         {
            _owner.setScale(param1.value.z,param1.value.w);
         }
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
         var _loc1_:GearSizeValue = this._storage[_controller.selectedPageId];
         if(!_loc1_)
         {
            _loc1_ = new GearSizeValue();
            this._storage[_controller.selectedPageId] = _loc1_;
         }
         _loc1_.width = _owner.width;
         _loc1_.height = _owner.height;
         _loc1_.scaleX = _owner.scaleX;
         _loc1_.scaleY = _owner.scaleY;
      }
      
      override public function updateFromRelations(param1:Number, param2:Number) : void
      {
         var _loc3_:GearSizeValue = null;
         if(_controller == null || this._storage == null)
         {
            return;
         }
         for each(_loc3_ in this._storage)
         {
            _loc3_.width += param1;
            _loc3_.height += param2;
         }
         GearSizeValue(this._default).width = GearSizeValue(this._default).width + param1;
         GearSizeValue(this._default).height = GearSizeValue(this._default).height + param2;
         this.updateState();
      }
   }
}

class GearSizeValue
{
   
   public var width:Number;
   
   public var height:Number;
   
   public var scaleX:Number;
   
   public var scaleY:Number;
   
   public function GearSizeValue(param1:Number = 0, param2:Number = 0, param3:Number = 0, param4:Number = 0)
   {
      super();
      this.width = param1;
      this.height = param2;
      this.scaleX = param3;
      this.scaleY = param4;
   }
}
