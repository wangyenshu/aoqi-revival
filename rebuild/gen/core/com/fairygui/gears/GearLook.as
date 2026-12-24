// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.GObject;
   import com.fairygui.UIPackage;
   import com.fairygui.tween.GTween;
   import com.fairygui.tween.GTweener;
   
   public class GearLook extends GearBase
   {
      
      private var _storage:Object;
      
      private var _default:GearLookValue;
      
      public function GearLook(param1:GObject)
      {
         super(param1);
      }
      
      override protected function init() : void
      {
         this._default = new GearLookValue(_owner.alpha,_owner.rotation,_owner.grayed,_owner.touchable);
         this._storage = {};
      }
      
      override protected function addStatus(param1:String, param2:String) : void
      {
         var _loc4_:GearLookValue = null;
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
            _loc4_ = new GearLookValue();
            this._storage[param1] = _loc4_;
         }
         _loc4_.alpha = parseFloat(_loc3_[0]);
         _loc4_.rotation = parseInt(_loc3_[1]);
         _loc4_.grayed = _loc3_[2] == "1" ? true : false;
         if(_loc3_.length < 4)
         {
            _loc4_.touchable = _owner.touchable;
         }
         else
         {
            _loc4_.touchable = _loc3_[3] == "1" ? true : false;
         }
      }
      
      override public function apply() : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:Boolean = false;
         var _loc1_:GearLookValue = this._storage[_controller.selectedPageId];
         if(!_loc1_)
         {
            _loc1_ = this._default;
         }
         if(_tweenConfig != null && _tweenConfig.tween && !UIPackage._constructing && !disableAllTweenEffect)
         {
            _owner._gearLocked = true;
            _owner.grayed = _loc1_.grayed;
            _owner.touchable = _loc1_.touchable;
            _owner._gearLocked = false;
            if(_tweenConfig._tweener != null)
            {
               if(!(_tweenConfig._tweener.endValue.x != _loc1_.alpha || _tweenConfig._tweener.endValue.y != _loc1_.rotation))
               {
                  return;
               }
               _tweenConfig._tweener.kill(true);
               _tweenConfig._tweener = null;
            }
            _loc2_ = _loc1_.alpha != _owner.alpha;
            _loc3_ = _loc1_.rotation != _owner.rotation;
            if(_loc2_ || _loc3_)
            {
               if(_owner.checkGearController(0,_controller))
               {
                  _tweenConfig._displayLockToken = _owner.addDisplayLock();
               }
               _tweenConfig._tweener = GTween.to2(_owner.alpha,_owner.rotation,_loc1_.alpha,_loc1_.rotation,_tweenConfig.duration).setDelay(_tweenConfig.delay).setEase(_tweenConfig.easeType).setUserData((_loc2_ ? 1 : 0) + (_loc3_ ? 2 : 0)).setTarget(this).onUpdate(this.__tweenUpdate).onComplete(this.__tweenComplete);
            }
         }
         else
         {
            _owner._gearLocked = true;
            _owner.alpha = _loc1_.alpha;
            _owner.rotation = _loc1_.rotation;
            _owner.grayed = _loc1_.grayed;
            _owner.touchable = _loc1_.touchable;
            _owner._gearLocked = false;
         }
      }
      
      private function __tweenUpdate(param1:GTweener) : void
      {
         var _loc2_:int = int(param1.userData);
         _owner._gearLocked = true;
         if((_loc2_ & 1) != 0)
         {
            _owner.alpha = param1.value.x;
         }
         if((_loc2_ & 2) != 0)
         {
            _owner.rotation = param1.value.y;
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
         var _loc1_:GearLookValue = this._storage[_controller.selectedPageId];
         if(!_loc1_)
         {
            _loc1_ = new GearLookValue();
            this._storage[_controller.selectedPageId] = _loc1_;
         }
         _loc1_.alpha = _owner.alpha;
         _loc1_.rotation = _owner.rotation;
         _loc1_.grayed = _owner.grayed;
         _loc1_.touchable = _owner.touchable;
      }
   }
}

class GearLookValue
{
   
   public var alpha:Number;
   
   public var rotation:Number;
   
   public var grayed:Boolean;
   
   public var touchable:Boolean;
   
   public function GearLookValue(param1:Number = 0, param2:Number = 0, param3:Boolean = false, param4:Boolean = true)
   {
      super();
      this.alpha = param1;
      this.rotation = param2;
      this.grayed = param3;
      this.touchable = param4;
   }
}
