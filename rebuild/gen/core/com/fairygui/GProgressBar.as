// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.tween.EaseType;
   import com.fairygui.tween.GTween;
   import com.fairygui.tween.GTweener;
   import com.fairygui.utils.ToolSet;
   
   public class GProgressBar extends GComponent
   {
      
      private var _min:Number;
      
      private var _max:Number;
      
      private var _value:Number;
      
      private var _titleType:int;
      
      private var _reverse:Boolean;
      
      private var _titleObject:GTextField;
      
      private var _aniObject:GObject;
      
      private var _barObjectH:GObject;
      
      private var _barObjectV:GObject;
      
      private var _barMaxWidth:int;
      
      private var _barMaxHeight:int;
      
      private var _barMaxWidthDelta:int;
      
      private var _barMaxHeightDelta:int;
      
      private var _barStartX:int;
      
      private var _barStartY:int;
      
      public function GProgressBar()
      {
         super();
         this._titleType = ProgressTitleType.Percent;
         this._value = 50;
         this._max = 100;
      }
      
      final public function get titleType() : int
      {
         return this._titleType;
      }
      
      final public function set titleType(param1:int) : void
      {
         if(this._titleType != param1)
         {
            this._titleType = param1;
            this.update(this._value);
         }
      }
      
      final public function get min() : Number
      {
         return this._min;
      }
      
      final public function set min(param1:Number) : void
      {
         if(this._min != param1)
         {
            this._min = param1;
            this.update(this._value);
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
            this.update(this._value);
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
            GTween.kill(this,false,this.update);
            this._value = param1;
            if(this._value < this._min)
            {
               this._value = this._min;
            }
            if(this._value > this._max)
            {
               this._value = this._max;
            }
            this.update(this._value);
         }
      }
      
      public function tweenValue(param1:Number, param2:Number) : GTweener
      {
         var _loc3_:Number = NaN;
         var _loc4_:GTweener = GTween.getTween(this,this.update);
         if(_loc4_ != null)
         {
            _loc3_ = _loc4_.value.x;
            _loc4_.kill();
         }
         else
         {
            _loc3_ = this._value;
         }
         this._value = param1;
         return GTween.to(_loc3_,this._value,param2).setTarget(this,this.update).setEase(EaseType.Linear);
      }
      
      public function update(param1:int) : void
      {
         var _loc2_:Number = ToolSet.clamp01((this._value - this._min) / (this._max - this._min));
         if(Boolean(this._titleObject))
         {
            switch(this._titleType)
            {
               case ProgressTitleType.Percent:
                  this._titleObject.text = Math.round(_loc2_ * 100) + "%";
                  break;
               case ProgressTitleType.ValueAndMax:
                  this._titleObject.text = Math.round(param1) + "/" + Math.round(this._max);
                  break;
               case ProgressTitleType.Value:
                  this._titleObject.text = "" + Math.round(param1);
                  break;
               case ProgressTitleType.Max:
                  this._titleObject.text = "" + Math.round(this._max);
            }
         }
         var _loc3_:int = this.width - this._barMaxWidthDelta;
         var _loc4_:int = this.height - this._barMaxHeightDelta;
         if(!this._reverse)
         {
            if(Boolean(this._barObjectH))
            {
               if(!this.setFillAmount(this._barObjectH,_loc2_))
               {
                  this._barObjectH.width = Math.round(_loc3_ * _loc2_);
               }
            }
            if(Boolean(this._barObjectV))
            {
               if(!this.setFillAmount(this._barObjectV,_loc2_))
               {
                  this._barObjectV.height = Math.round(_loc4_ * _loc2_);
               }
            }
         }
         else
         {
            if(Boolean(this._barObjectH))
            {
               if(!this.setFillAmount(this._barObjectH,1 - _loc2_))
               {
                  this._barObjectH.width = Math.round(_loc3_ * _loc2_);
                  this._barObjectH.x = this._barStartX + (_loc3_ - this._barObjectH.width);
               }
            }
            if(Boolean(this._barObjectV))
            {
               if(!this.setFillAmount(this._barObjectV,1 - _loc2_))
               {
                  this._barObjectV.height = Math.round(_loc4_ * _loc2_);
                  this._barObjectV.y = this._barStartY + (_loc4_ - this._barObjectV.height);
               }
            }
         }
         if(this._aniObject is GMovieClip)
         {
            GMovieClip(this._aniObject).frame = Math.round(_loc2_ * 100);
         }
         else if(this._aniObject is GSwfObject)
         {
            GSwfObject(this._aniObject).frame = Math.round(_loc2_ * 100);
         }
      }
      
      private function setFillAmount(param1:GObject, param2:Number) : Boolean
      {
         if(param1 is GImage && GImage(param1).fillMethod != FillMethod.None)
         {
            GImage(param1).fillAmount = param2;
            return true;
         }
         return false;
      }
      
      override protected function constructFromXML(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.constructFromXML(param1,param2);
         param1 = param1.ProgressBar[0];
         _loc3_ = param1.@titleType;
         if(Boolean(_loc3_))
         {
            this._titleType = ProgressTitleType.parse(_loc3_);
         }
         this._reverse = param1.@reverse == "true";
         this._titleObject = getChild("title") as GTextField;
         this._barObjectH = getChild("bar");
         this._barObjectV = getChild("bar_v");
         this._aniObject = getChild("ani");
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
            this.update(this._value);
         }
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         super.setup_afterAdd(param1,param2);
         param1 = param1.ProgressBar[0];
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
         this.update(this._value);
      }
   }
}

