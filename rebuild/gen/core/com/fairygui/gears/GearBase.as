// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.Controller;
   import com.fairygui.GObject;
   import com.fairygui.tween.EaseType;
   
   public class GearBase
   {
      
      public static var disableAllTweenEffect:Boolean = false;
      
      private static var Classes:Array = null;
      
      private static const NameToIndex:Object = {
         "gearDisplay":0,
         "gearXY":1,
         "gearSize":2,
         "gearLook":3,
         "gearColor":4,
         "gearAni":5,
         "gearText":6,
         "gearIcon":7,
         "gearDisplay2":8,
         "gearFontSize":9
      };
      
      protected var _owner:GObject;
      
      protected var _controller:Controller;
      
      protected var _tweenConfig:GearTweenConfig;
      
      public function GearBase(param1:GObject)
      {
         super();
         this._owner = param1;
      }
      
      public static function create(param1:GObject, param2:int) : GearBase
      {
         if(!Classes)
         {
            Classes = [GearDisplay,GearXY,GearSize,GearLook,GearColor,GearAnimation,GearText,GearIcon,GearDisplay2,GearFontSize];
         }
         return new GearBase.Classes[param2](param1);
      }
      
      public static function getIndexByName(param1:String) : int
      {
         var _loc2_:* = NameToIndex[param1];
         if(_loc2_ == undefined)
         {
            return -1;
         }
         return int(_loc2_);
      }
      
      public function dispose() : void
      {
         if(this._tweenConfig != null && this._tweenConfig._tweener != null)
         {
            this._tweenConfig._tweener.kill();
            this._tweenConfig._tweener = null;
         }
      }
      
      final public function get controller() : Controller
      {
         return this._controller;
      }
      
      public function set controller(param1:Controller) : void
      {
         if(param1 != this._controller)
         {
            this._controller = param1;
            if(Boolean(this._controller))
            {
               this.init();
            }
         }
      }
      
      public function get tweenConfig() : GearTweenConfig
      {
         if(this._tweenConfig == null)
         {
            this._tweenConfig = new GearTweenConfig();
         }
         return this._tweenConfig;
      }
      
      public function setup(param1:XML) : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         this._controller = this._owner.parent.getController(param1.@controller);
         if(!this._controller)
         {
            return;
         }
         this.init();
         _loc2_ = param1.@tween;
         if(Boolean(_loc2_))
         {
            this._tweenConfig = new GearTweenConfig();
            _loc2_ = param1.@ease;
            if(Boolean(_loc2_))
            {
               this._tweenConfig.easeType = EaseType.parseEaseType(_loc2_);
            }
            _loc2_ = param1.@duration;
            if(Boolean(_loc2_))
            {
               this._tweenConfig.duration = parseFloat(_loc2_);
            }
            _loc2_ = param1.@delay;
            if(Boolean(_loc2_))
            {
               this._tweenConfig.delay = parseFloat(_loc2_);
            }
         }
         _loc2_ = param1.@pages;
         if(Boolean(_loc2_))
         {
            _loc3_ = _loc2_.split(",");
         }
         if(this is GearDisplay)
         {
            GearDisplay(this).pages = _loc3_;
         }
         else if(this is GearDisplay2)
         {
            GearDisplay2(this).pages = _loc3_;
            GearDisplay2(this).condition = param1.@condition;
         }
         else
         {
            if(Boolean(_loc3_))
            {
               _loc2_ = param1.@values;
               _loc4_ = _loc2_.split("|");
               _loc5_ = 0;
               while(_loc5_ < _loc3_.length)
               {
                  _loc2_ = _loc4_[_loc5_];
                  if(_loc2_ == null)
                  {
                     _loc2_ = "";
                  }
                  this.addStatus(_loc3_[_loc5_],_loc2_);
                  _loc5_++;
               }
            }
            _loc2_ = param1["default"];
            if(Boolean(_loc2_))
            {
               this.addStatus(null,_loc2_);
            }
         }
      }
      
      public function updateFromRelations(param1:Number, param2:Number) : void
      {
      }
      
      protected function addStatus(param1:String, param2:String) : void
      {
      }
      
      protected function init() : void
      {
      }
      
      public function apply() : void
      {
      }
      
      public function updateState() : void
      {
      }
   }
}

