// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.numcount
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import mmo.common.DisplayUtil;
   import mmo.util.emulator.InteractiveObjectEmulator;
   import mmo.util.emulator.TextFieldEmulator;
   
   public class NumCount extends EventDispatcher
   {
      
      private var _addBtn:InteractiveObjectEmulator;
      
      private var _decBtn:InteractiveObjectEmulator;
      
      private var _tfCount:TextFieldEmulator;
      
      private var _maxValue:int;
      
      private var _minValue:int;
      
      private var _value:int;
      
      private var _isApplyGray:Boolean;
      
      private var _margin:int;
      
      public function NumCount(param1:*, param2:*, param3:*, param4:int = 9999, param5:int = 1, param6:Boolean = true, param7:int = -1, param8:int = 1)
      {
         super();
         this._addBtn = new InteractiveObjectEmulator(param1);
         this._decBtn = new InteractiveObjectEmulator(param2);
         this._tfCount = new TextFieldEmulator(param3);
         this._minValue = param5;
         this._maxValue = param4;
         this._value = param7 == -1 ? param5 : param7;
         this._isApplyGray = param6;
         this._margin = param8;
         this.setValue(this._value);
         this.init();
      }
      
      private function init() : void
      {
         this.initCoponent();
         this.initEventListener();
         this.updateComponent(this._value);
      }
      
      private function initCoponent() : void
      {
         this._tfCount.restrict = "0-9";
         this._tfCount.selectable = true;
         this._tfCount.text = this._value.toString();
      }
      
      private function initEventListener() : void
      {
         if(!this._addBtn.hasEventListener(MouseEvent.CLICK))
         {
            this._addBtn.addEventListener(MouseEvent.CLICK,this.onClickAdd);
         }
         if(!this._decBtn.hasEventListener(MouseEvent.CLICK))
         {
            this._decBtn.addEventListener(MouseEvent.CLICK,this.onClickDec);
         }
         if(!this._tfCount.hasEventListener(Event.CHANGE))
         {
            this._tfCount.addEventListener(Event.CHANGE,this.onChangeText);
         }
      }
      
      private function onChangeText(param1:Event) : void
      {
         this.setValue(parseInt(this._tfCount.text));
      }
      
      private function onClickAdd(param1:MouseEvent) : void
      {
         this.setValue(parseInt(this._tfCount.text) + this._margin);
      }
      
      private function onClickDec(param1:MouseEvent) : void
      {
         this.setValue(parseInt(this._tfCount.text) - this._margin);
      }
      
      private function setValue(param1:int) : void
      {
         var _loc2_:int = 0;
         if(param1 > this._maxValue)
         {
            _loc2_ = this._maxValue;
         }
         else if(param1 < this._minValue)
         {
            _loc2_ = this._minValue;
         }
         else
         {
            _loc2_ = param1;
         }
         this.updateComponent(_loc2_);
         var _loc3_:int = this._value;
         this._value = _loc2_;
         if(_loc3_ != this._value)
         {
            this.dispatchEvent(new NumCountEvent(NumCountEvent.VALUE_UPDATE,{"value":this._value}));
         }
      }
      
      private function updateComponent(param1:int) : void
      {
         if(this._isApplyGray)
         {
            DisplayUtil.clearFilters(this._addBtn.source);
            DisplayUtil.clearFilters(this._decBtn.source);
            this._decBtn.mouseEnabled = true;
            this._addBtn.mouseEnabled = true;
            if(param1 <= this._minValue)
            {
               DisplayUtil.applyGray(this._decBtn.source);
               this._decBtn.mouseEnabled = false;
            }
            if(param1 >= this._maxValue)
            {
               DisplayUtil.applyGray(this._addBtn.source);
               this._addBtn.mouseEnabled = false;
            }
         }
         this._tfCount.text = param1.toString();
      }
      
      public function get value() : int
      {
         return this._value;
      }
      
      public function set value(param1:int) : void
      {
         this.setValue(param1);
      }
      
      public function set maxValue(param1:int) : *
      {
         if(param1 < this._minValue)
         {
            return;
         }
         this._maxValue = param1;
         this.setValue(this._value);
      }
      
      public function set minValue(param1:int) : *
      {
         if(param1 > this._maxValue)
         {
            return;
         }
         this._minValue = param1;
         this.setValue(this._value);
      }
      
      public function dispose() : void
      {
         this._addBtn.removeEventListener(MouseEvent.CLICK,this.onClickAdd);
         this._decBtn.removeEventListener(MouseEvent.CLICK,this.onClickDec);
         this._tfCount.removeEventListener(Event.CHANGE,this.onChangeText);
         this._tfCount = null;
         this._addBtn = null;
         this._decBtn = null;
      }
      
      public function setEnable(param1:Boolean) : void
      {
         this._addBtn.visible = param1;
         this._decBtn.visible = param1;
         this._tfCount.visible = param1;
      }
      
      public function set margin(param1:int) : void
      {
         this._margin = param1;
      }
   }
}

