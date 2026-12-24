// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.GTouchEvent;
   import com.fairygui.event.StateChangeEvent;
   import com.fairygui.utils.ToolSet;
   import flash.geom.Point;
   
   [Event(name="stateChanged",type="com.fairygui.event.StateChangeEvent")]
   public class GSlider extends GComponent
   {
      
      private var _min:Number;
      
      private var _max:Number;
      
      private var _value:Number;
      
      private var _titleType:int;
      
      private var _reverse:Boolean;
      
      private var _wholeNumbers:Boolean;
      
      private var _titleObject:GTextField;
      
      private var _barObjectH:GObject;
      
      private var _barObjectV:GObject;
      
      private var _barMaxWidth:int;
      
      private var _barMaxHeight:int;
      
      private var _barMaxWidthDelta:int;
      
      private var _barMaxHeightDelta:int;
      
      private var _gripObject:GObject;
      
      private var _clickPos:Point;
      
      private var _clickPercent:Number;
      
      private var _barStartX:int;
      
      private var _barStartY:int;
      
      public var changeOnClick:Boolean = true;
      
      public var canDrag:Boolean = true;
      
      public function GSlider()
      {
         super();
         this._titleType = ProgressTitleType.Percent;
         this._value = 50;
         this._max = 100;
         this._clickPos = new Point();
      }
      
      final public function get titleType() : int
      {
         return this._titleType;
      }
      
      final public function set titleType(param1:int) : void
      {
         this._titleType = param1;
      }
      
      public function get wholeNumbers() : Boolean
      {
         return this._wholeNumbers;
      }
      
      public function set wholeNumbers(param1:Boolean) : void
      {
         if(this._wholeNumbers != param1)
         {
            this._wholeNumbers = param1;
            this.update();
         }
      }
      
      public function get min() : Number
      {
         return this._min;
      }
      
      public function set min(param1:Number) : void
      {
         if(this._min != param1)
         {
            this._min = param1;
            this.update();
         }
      }
      
      final public function get max() : Number
      {
         return this._max;
      }
      
      final public function set max(param1:Number) : void
      {
         if(this._max != param1)
         {
            this._max = param1;
            this.update();
         }
      }
      
      final public function get value() : Number
      {
         return this._value;
      }
      
      final public function set value(param1:Number) : void
      {
         if(this._value != param1)
         {
            this._value = param1;
            this.update();
         }
      }
      
      public function update() : void
      {
         this.updateWithPercent((this._value - this._min) / (this._max - this._min),false);
      }
      
      private function updateWithPercent(param1:Number, param2:Boolean) : void
      {
         var _loc5_:Number = NaN;
         param1 = ToolSet.clamp01(param1);
         if(param2)
         {
            _loc5_ = ToolSet.clamp(this._min + (this._max - this._min) * param1,this._min,this._max);
            if(this._wholeNumbers)
            {
               _loc5_ = Math.round(_loc5_);
               param1 = ToolSet.clamp01((_loc5_ - this._min) / (this._max - this._min));
            }
            if(_loc5_ != this._value)
            {
               this._value = _loc5_;
               dispatchEvent(new StateChangeEvent(StateChangeEvent.CHANGED));
            }
         }
         if(Boolean(this._titleObject))
         {
            switch(this._titleType)
            {
               case ProgressTitleType.Percent:
                  this._titleObject.text = Math.round(param1 * 100) + "%";
                  break;
               case ProgressTitleType.ValueAndMax:
                  this._titleObject.text = this._value + "/" + this._max;
                  break;
               case ProgressTitleType.Value:
                  this._titleObject.text = "" + this._value;
                  break;
               case ProgressTitleType.Max:
                  this._titleObject.text = "" + this._max;
            }
         }
         var _loc3_:int = this.width - this._barMaxWidthDelta;
         var _loc4_:int = this.height - this._barMaxHeightDelta;
         if(!this._reverse)
         {
            if(Boolean(this._barObjectH))
            {
               this._barObjectH.width = Math.round(_loc3_ * param1);
            }
            if(Boolean(this._barObjectV))
            {
               this._barObjectV.height = Math.round(_loc4_ * param1);
            }
         }
         else
         {
            if(Boolean(this._barObjectH))
            {
               this._barObjectH.width = Math.round(_loc3_ * param1);
               this._barObjectH.x = this._barStartX + (_loc3_ - this._barObjectH.width);
            }
            if(Boolean(this._barObjectV))
            {
               this._barObjectV.height = Math.round(_loc4_ * param1);
               this._barObjectV.y = this._barStartY + (_loc4_ - this._barObjectV.height);
            }
         }
      }
      
      override protected function constructFromXML(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.constructFromXML(param1,param2);
         param1 = param1.Slider[0];
         _loc3_ = param1.@titleType;
         if(Boolean(_loc3_))
         {
            this._titleType = ProgressTitleType.parse(_loc3_);
         }
         this._reverse = param1.@reverse == "true";
         this._wholeNumbers = param1.@wholeNumbers == "true";
         this.changeOnClick = param1.@changeOnClick != "false";
         this._titleObject = getChild("title") as GTextField;
         this._barObjectH = getChild("bar");
         this._barObjectV = getChild("bar_v");
         this._gripObject = getChild("grip");
         if(Boolean(this._barObjectH))
         {
            this._barMaxWidth = this._barObjectH.width;
            this._barMaxWidthDelta = this.width - this._barMaxWidth;
            this._barStartX = this._barObjectH.x;
         }
         if(Boolean(this._barObjectV))
         {
            this._barMaxHeight = this._barObjectV.height;
            this._barMaxHeightDelta = this.height - this._barMaxHeight;
            this._barStartY = this._barObjectV.y;
         }
         if(Boolean(this._gripObject))
         {
            this._gripObject.addEventListener(GTouchEvent.BEGIN,this.__gripMouseDown);
            this._gripObject.addEventListener(GTouchEvent.DRAG,this.__gripMouseMove);
         }
         addEventListener(GTouchEvent.BEGIN,this.__barMouseDown);
      }
      
      override protected function handleSizeChanged() : void
      {
         super.handleSizeChanged();
         if(Boolean(this._barObjectH))
         {
            this._barMaxWidth = this.width - this._barMaxWidthDelta;
         }
         if(Boolean(this._barObjectV))
         {
            this._barMaxHeight = this.height - this._barMaxHeightDelta;
         }
         if(!this._underConstruct)
         {
            this.update();
         }
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         super.setup_afterAdd(param1,param2);
         param1 = param1.Slider[0];
         if(Boolean(param1))
         {
            this._value = parseInt(param1.@value);
            if(isNaN(this._value))
            {
               this._value = 0;
            }
            this._max = parseInt(param1.@max);
            if(isNaN(this._max))
            {
               this._max = 0;
            }
            this._min = parseInt(param1.@min);
            if(isNaN(this._min))
            {
               this._min = 0;
            }
         }
         this.update();
      }
      
      private function __gripMouseDown(param1:GTouchEvent) : void
      {
         this.canDrag = true;
         param1.stopPropagation();
         this._clickPos = this.globalToLocal(param1.stageX,param1.stageY);
         this._clickPercent = ToolSet.clamp01((this._value - this._min) / (this._max - this._min));
      }
      
      private function __gripMouseMove(param1:GTouchEvent) : void
      {
         var _loc5_:Number = NaN;
         if(!this.canDrag)
         {
            return;
         }
         var _loc2_:Point = this.globalToLocal(param1.stageX,param1.stageY);
         var _loc3_:int = _loc2_.x - this._clickPos.x;
         var _loc4_:int = _loc2_.y - this._clickPos.y;
         if(this._reverse)
         {
            _loc3_ = -_loc3_;
            _loc4_ = -_loc4_;
         }
         if(Boolean(this._barObjectH))
         {
            _loc5_ = this._clickPercent + _loc3_ / this._barMaxWidth;
         }
         else
         {
            _loc5_ = this._clickPercent + _loc4_ / this._barMaxHeight;
         }
         this.updateWithPercent(_loc5_,true);
      }
      
      private function __barMouseDown(param1:GTouchEvent) : void
      {
         var _loc4_:Number = NaN;
         if(!this.changeOnClick || this._gripObject == null)
         {
            return;
         }
         var _loc2_:Point = this._gripObject.globalToLocal(param1.stageX,param1.stageY);
         var _loc3_:Number = ToolSet.clamp01((this._value - this._min) / (this._max - this._min));
         if(Boolean(this._barObjectH))
         {
            _loc4_ = (_loc2_.x - this._gripObject.width / 2) / this._barMaxWidth;
         }
         if(Boolean(this._barObjectV))
         {
            _loc4_ = (_loc2_.y - this._gripObject.height / 2) / this._barMaxHeight;
         }
         if(this._reverse)
         {
            _loc3_ -= _loc4_;
         }
         else
         {
            _loc3_ += _loc4_;
         }
         this.updateWithPercent(_loc3_,true);
      }
   }
}

