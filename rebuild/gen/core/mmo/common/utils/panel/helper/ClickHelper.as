// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.helper
{
   import com.fairygui.GButton;
   import com.fairygui.GObject;
   import com.fairygui.event.GTouchEvent;
   import flash.display.DisplayObject;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import mmo.common.eventdispatcher.CommonEvent;
   
   public class ClickHelper extends EventDispatcher
   {
      
      public static const ON_HIT_REGISTER:String = "onHitRegister";
      
      public var res:EventDispatcher;
      
      private var stateButtonEnbale:Boolean = true;
      
      private var stopEvent:Boolean;
      
      private var clickFuncDictionary:Dictionary = new Dictionary(true);
      
      private var regexFuncDictionary:Dictionary = new Dictionary(false);
      
      private var clickFuncReturnTargetDictionary:Dictionary = new Dictionary(true);
      
      private var regexFuncReturnTargetDictionary:Dictionary = new Dictionary(false);
      
      private var pausing:Boolean = false;
      
      public function ClickHelper(param1:EventDispatcher)
      {
         super();
         this.res = param1;
         this.res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         if(this.res is DisplayObject)
         {
            this.res.addEventListener(MouseEvent.CLICK,this.onClick);
         }
         else if(this.res is GObject)
         {
            this.res.addEventListener(GTouchEvent.CLICK,this.onClick);
         }
      }
      
      public function setStateButtonEnbale(param1:Boolean) : void
      {
         this.stateButtonEnbale = param1;
      }
      
      public function setStopImmediatePropagation(param1:Boolean) : void
      {
         this.stopEvent = param1;
      }
      
      public function setPausing(param1:Boolean) : void
      {
         this.pausing = param1;
      }
      
      public function regClickFunc(param1:String, param2:Function, param3:* = null, param4:Array = null) : *
      {
         this.clickFuncDictionary[param1] = {
            "func":param2,
            "theObj":param3,
            "argArray":param4
         };
      }
      
      public function regRegexFunc(param1:*, param2:Function, param3:* = null, param4:Array = null) : *
      {
         this.regexFuncDictionary[param1] = {
            "func":param2,
            "theObj":param3,
            "argArray":param4
         };
      }
      
      public function rmClickFunc(param1:*) : *
      {
         if(param1 is String)
         {
            this.clickFuncDictionary[param1] = null;
            delete this.clickFuncDictionary[param1];
            this.clickFuncReturnTargetDictionary[param1] = null;
            delete this.clickFuncReturnTargetDictionary[param1];
         }
         else
         {
            this.findSamePatternAndDelete(param1,this.regexFuncDictionary);
            this.findSamePatternAndDelete(param1,this.regexFuncReturnTargetDictionary);
         }
      }
      
      private function findSamePatternAndDelete(param1:*, param2:Dictionary) : void
      {
         var _loc3_:* = undefined;
         for(_loc3_ in param2)
         {
            if(_loc3_.toString() == param1.toString())
            {
               param2[_loc3_] = null;
               delete param2[_loc3_];
               break;
            }
         }
      }
      
      public function regClickFuncWithTarget(param1:String, param2:Function, param3:* = null, param4:Array = null) : void
      {
         this.clickFuncReturnTargetDictionary[param1] = {
            "func":param2,
            "theObj":param3,
            "argArray":param4
         };
      }
      
      public function regRegexFuncWithTarget(param1:*, param2:Function, param3:* = null, param4:Array = null) : void
      {
         this.regexFuncReturnTargetDictionary[param1] = {
            "func":param2,
            "theObj":param3,
            "argArray":param4
         };
      }
      
      private function onClick(param1:Event) : void
      {
         var _loc2_:* = undefined;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         if(this.stopEvent)
         {
            param1.stopImmediatePropagation();
         }
         if(param1 is MouseEvent)
         {
            _loc2_ = param1.target;
         }
         else if(param1 is GTouchEvent)
         {
            _loc2_ = GObject.cast((param1 as GTouchEvent).realTarget);
         }
         if(_loc2_ == null)
         {
            return;
         }
         if(this.pausing)
         {
            return;
         }
         if(!this.stateButtonEnbale && (_loc2_ is SimpleButton && !SimpleButton(_loc2_).enabled || _loc2_ is GButton && !GButton(_loc2_).enabled))
         {
            return;
         }
         var _loc3_:String = _loc2_.name;
         var _loc4_:Boolean = false;
         if(this.clickFuncDictionary.hasOwnProperty(_loc3_) || this.clickFuncReturnTargetDictionary.hasOwnProperty(_loc3_))
         {
            if(this.clickFuncDictionary.hasOwnProperty(_loc3_))
            {
               _loc4_ = this.handleClickFunc(this.clickFuncDictionary,_loc2_,false);
            }
            if(this.clickFuncReturnTargetDictionary.hasOwnProperty(_loc3_))
            {
               _loc4_ = this.handleClickFunc(this.clickFuncReturnTargetDictionary,_loc2_,true);
            }
         }
         else
         {
            _loc5_ = this.handleRegexFunc(this.regexFuncDictionary,_loc2_,false);
            _loc6_ = this.handleRegexFunc(this.regexFuncReturnTargetDictionary,_loc2_,true);
            _loc4_ = _loc5_ || _loc6_;
         }
         if(_loc4_)
         {
            this.dispatchEvent(new CommonEvent(ON_HIT_REGISTER,_loc3_));
         }
      }
      
      private function handleRegexFunc(param1:Dictionary, param2:*, param3:Boolean) : Boolean
      {
         var _loc6_:* = undefined;
         var _loc7_:Object = null;
         var _loc8_:Function = null;
         var _loc9_:Array = null;
         var _loc4_:Boolean = false;
         var _loc5_:String = param2.name;
         for(_loc6_ in param1)
         {
            if(Boolean(_loc5_.match(_loc6_)))
            {
               _loc7_ = param1[_loc6_];
               _loc8_ = _loc7_.func;
               _loc9_ = _loc7_.argArray;
               if(param3)
               {
                  if(_loc9_ != null)
                  {
                     _loc9_ = [param2].concat(_loc9_);
                  }
                  else
                  {
                     _loc9_ = [param2];
                  }
               }
               else if(_loc9_ != null)
               {
                  _loc9_ = [_loc5_].concat(_loc9_);
               }
               else
               {
                  _loc9_ = [_loc5_];
               }
               this.applyFuncP(_loc8_,_loc7_.theObj,_loc9_,_loc5_);
               _loc4_ = true;
            }
         }
         return _loc4_;
      }
      
      private function handleClickFunc(param1:Dictionary, param2:*, param3:Boolean) : Boolean
      {
         var _loc4_:Boolean = false;
         var _loc5_:Object = param1[param2.name];
         var _loc6_:Function = _loc5_.func;
         var _loc7_:Array = _loc5_.argArray;
         if(_loc7_ == null || _loc7_.length == 0)
         {
            _loc7_ = [];
         }
         if(param3)
         {
            this.applyFuncP(_loc6_,_loc5_.theObj,[param2].concat(_loc7_),param2.name);
         }
         else
         {
            this.applyFuncP(_loc6_,_loc5_.theObj,_loc7_,param2.name);
         }
         return true;
      }
      
      private function onRemoved(param1:Event) : void
      {
         this.dispose();
      }
      
      public function dispose() : void
      {
         if(this.res == null)
         {
            return;
         }
         this.res.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         if(this.res is DisplayObject)
         {
            this.res.removeEventListener(MouseEvent.CLICK,this.onClick);
         }
         else if(this.res is GObject)
         {
            this.res.removeEventListener(GTouchEvent.CLICK,this.onClick);
         }
         this.res = null;
         this.diposeDictionary(this.clickFuncDictionary);
         this.diposeDictionary(this.regexFuncDictionary);
         this.diposeDictionary(this.clickFuncReturnTargetDictionary);
         this.diposeDictionary(this.regexFuncReturnTargetDictionary);
      }
      
      private function diposeDictionary(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         for(_loc2_ in param1)
         {
            param1[_loc2_] = null;
            delete param1[_loc2_];
         }
      }
      
      private function applyFuncP(param1:Function, param2:* = null, param3:* = null, param4:String = "") : void
      {
         var func:Function = param1;
         var thisArg:* = param2;
         var argArray:* = param3;
         var targetName:String = param4;
         try
         {
            this.applyFunc(func,thisArg,argArray);
         }
         catch(e:Error)
         {
            e.message = e.message + " [@ClickHelper,name=\"" + targetName + "\",rootCls=\"" + getQualifiedClassName(res) + "\"]";
            throw e;
         }
      }
      
      protected function applyFunc(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param2,param3);
         }
      }
   }
}

