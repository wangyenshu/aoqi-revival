// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.numcount
{
   import com.fairygui.GButton;
   import com.fairygui.GObject;
   import com.fairygui.GTextInput;
   import flash.display.InteractiveObject;
   import flash.display.SimpleButton;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.ui.Keyboard;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.util.emulator.ButtonEmulator;
   import mmo.util.emulator.TextFieldEmulator;
   
   public class NumCountX extends EventDispatcher
   {
      
      private var _txtIndicator:TextFieldEmulator;
      
      private var _btnIncrease:ButtonEmulator;
      
      private var _btnDecrease:ButtonEmulator;
      
      private var _currentValue:int = 0;
      
      private var _minValue:int = 0;
      
      private var _maxValue:int = 2147483647;
      
      private var _valueUpdateCallback:Function = null;
      
      private var _groups:Vector.<NumCountX>;
      
      public function NumCountX(param1:*, param2:*, param3:*, param4:* = null, param5:Vector.<NumCountX> = null)
      {
         super();
         if(param1.parent == null)
         {
            throw new Error("txtIndicator\'s parent is null.");
         }
         this._txtIndicator = new TextFieldEmulator(param1);
         this._txtIndicator.restrict = "0-9";
         this._txtIndicator.text = this._currentValue.toString();
         this._btnIncrease = new ButtonEmulator(param2);
         this._btnDecrease = new ButtonEmulator(param3);
         var _loc6_:EventBinder = new EventBinder(this._txtIndicator.parent).bind(param4 == null ? this._txtIndicator.parent : param4,MouseEvent.CLICK,this.onClick);
         if(this._txtIndicator.source is GTextInput)
         {
            _loc6_.bind(this._txtIndicator.asGObject.displayObject,TextEvent.TEXT_INPUT,this.onTextInput);
         }
         else
         {
            _loc6_.bind(this._txtIndicator,TextEvent.TEXT_INPUT,this.onTextInput);
         }
         _loc6_.bind(this._txtIndicator,KeyboardEvent.KEY_UP,this.onKeyUp);
         this._groups = param5;
      }
      
      private static function setButtonEnabled(param1:ButtonEmulator, param2:Boolean) : void
      {
         if(param1.enabled = param2)
         {
            DisplayUtil.clearFilters(param1.source);
         }
         else
         {
            DisplayUtil.applyGray(param1.source);
         }
      }
      
      private function onClick(param1:MouseEvent) : void
      {
         var _loc2_:* = GObject.castEventTarget(param1);
         if(_loc2_ != this._txtIndicator.source)
         {
            if(this._txtIndicator.text == "")
            {
               this.setIndicatorText(this._minValue);
               this.fireValueUpdate(this._minValue);
            }
            if(!(_loc2_ is SimpleButton || _loc2_ is GButton) || Boolean(_loc2_["enabled"]))
            {
               if(_loc2_ == this._btnIncrease.source)
               {
                  this.fireValueUpdate(int(this._txtIndicator.text) + 1);
               }
               else if(_loc2_ == this._btnDecrease.source)
               {
                  this.fireValueUpdate(int(this._txtIndicator.text) - 1);
               }
            }
            if(!this.isOneOf(_loc2_))
            {
               if(this._txtIndicator.stage != null)
               {
                  this._txtIndicator.stage.focus = param1.currentTarget as InteractiveObject;
               }
            }
         }
      }
      
      private function isOneOf(param1:*) : Boolean
      {
         if(this._groups == null)
         {
            return false;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this._groups.length)
         {
            if(this._groups[_loc2_]._txtIndicator.source == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      private function onTextInput(param1:TextEvent) : void
      {
         if(isNaN(parseInt(param1.text)))
         {
            return;
         }
         var _loc2_:String = "" + this._txtIndicator.text.substring(0,this._txtIndicator.selectionBeginIndex) + param1.text + this._txtIndicator.text.substring(this._txtIndicator.selectionEndIndex);
         if(_loc2_.length > 1 && _loc2_.charAt(0) == "0")
         {
            if(this._txtIndicator.text == "0")
            {
               this.setIndicatorText(int(_loc2_),param1);
               this.fireValueUpdate(int(_loc2_));
            }
            else
            {
               param1.preventDefault();
            }
         }
         else
         {
            this.fireValueUpdate(int(_loc2_),param1);
         }
      }
      
      private function onKeyUp(param1:KeyboardEvent) : void
      {
         if(param1.charCode == Keyboard.BACKSPACE)
         {
            this.fireValueUpdate();
         }
         else if(param1.ctrlKey && param1.charCode == Keyboard.V)
         {
            this.fireValueUpdate();
         }
      }
      
      private function fireValueUpdate(param1:int = -1, param2:TextEvent = null, param3:Boolean = false) : void
      {
         if(param1 == -1)
         {
            if(this._txtIndicator.text == "")
            {
               param1 = this._minValue;
            }
            else
            {
               param1 = int(this._txtIndicator.text);
            }
         }
         if(param1 < this._minValue)
         {
            this.setIndicatorText(param1 = this._minValue,param2);
         }
         else if(param1 > this._maxValue)
         {
            this.setIndicatorText(param1 = this._maxValue,param2);
         }
         else if(param2 == null && int(this._txtIndicator.text) != param1)
         {
            this.setIndicatorText(param1);
         }
         setButtonEnabled(this._btnIncrease,param1 < this._maxValue);
         setButtonEnabled(this._btnDecrease,param1 > this._minValue);
         dispatchEvent(new NumCountEvent(NumCountEvent.VALUE_UPDATE,{
            "value":this._currentValue = param1,
            "causeByRangeUpdated":param3
         }));
         if(this._valueUpdateCallback != null)
         {
            this._valueUpdateCallback.call(null,param1);
         }
      }
      
      private function setIndicatorText(param1:int, param2:TextEvent = null) : void
      {
         if(param2 != null)
         {
            param2.preventDefault();
         }
         this._txtIndicator.text = param1.toString();
         this._txtIndicator.setSelection(this._txtIndicator.text.length,this._txtIndicator.text.length);
      }
      
      public function setValueUpdateCallback(param1:Function) : NumCountX
      {
         this._valueUpdateCallback = param1;
         return this;
      }
      
      public function setValues(param1:int, param2:int, param3:int = -1) : NumCountX
      {
         this.minValue = param1;
         this.maxValue = param2;
         if(param3 == -1)
         {
            this.currentValue = param1;
         }
         else
         {
            this.currentValue = param3;
         }
         return this;
      }
      
      public function get minValue() : int
      {
         return this._minValue;
      }
      
      public function set minValue(param1:int) : void
      {
         if((this._minValue = param1) > int(this._txtIndicator.text))
         {
            this.fireValueUpdate(param1,null,true);
         }
         else
         {
            setButtonEnabled(this._btnIncrease,this._currentValue < this._maxValue);
            setButtonEnabled(this._btnDecrease,this._currentValue > this._minValue);
         }
      }
      
      public function get maxValue() : int
      {
         return this._maxValue;
      }
      
      public function set maxValue(param1:int) : void
      {
         if((this._maxValue = param1) < int(this._txtIndicator.text))
         {
            this.fireValueUpdate(param1,null,true);
         }
         else
         {
            setButtonEnabled(this._btnIncrease,this._currentValue < this._maxValue);
            setButtonEnabled(this._btnDecrease,this._currentValue > this._minValue);
         }
      }
      
      public function get currentValue() : int
      {
         return this._currentValue;
      }
      
      public function set currentValue(param1:int) : void
      {
         this.fireValueUpdate(param1);
      }
   }
}

