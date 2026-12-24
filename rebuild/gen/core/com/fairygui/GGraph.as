// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.utils.PointList;
   import com.fairygui.utils.ToolSet;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.GraphicsPathCommand;
   import flash.display.LineScaleMode;
   import flash.display.Sprite;
   
   public class GGraph extends GObject
   {
      
      private static var helperCmds:Vector.<int> = new Vector.<int>();
      
      private static var helperPointList:PointList = new PointList();
      
      private var _graphics:Graphics;
      
      private var _type:int;
      
      private var _lineSize:int;
      
      private var _lineColor:int;
      
      private var _lineAlpha:Number;
      
      private var _fillColor:int;
      
      private var _fillAlpha:Number;
      
      private var _fillBitmapData:BitmapData;
      
      private var _corner:Array;
      
      private var _sides:int;
      
      private var _startAngle:Number;
      
      private var _polygonPoints:PointList;
      
      private var _distances:Array;
      
      public function GGraph()
      {
         super();
         this._lineSize = 1;
         this._lineAlpha = 1;
         this._fillAlpha = 1;
         this._fillColor = 16777215;
         this._startAngle = 0;
      }
      
      public function get graphics() : Graphics
      {
         if(Boolean(this._graphics))
         {
            return this._graphics;
         }
         this.delayCreateDisplayObject();
         this._graphics = Sprite(displayObject).graphics;
         return this._graphics;
      }
      
      public function get color() : uint
      {
         return this._fillColor;
      }
      
      public function set color(param1:uint) : void
      {
         if(this._fillColor != param1)
         {
            this._fillColor = param1;
            updateGear(4);
            if(this._type != 0)
            {
               this.updateGraph();
            }
         }
      }
      
      public function drawRect(param1:int, param2:int, param3:Number, param4:int, param5:Number, param6:Array = null) : void
      {
         this._type = 1;
         this._lineSize = param1;
         this._lineColor = param2;
         this._lineAlpha = param3;
         this._fillColor = param4;
         this._fillAlpha = param5;
         this._fillBitmapData = null;
         this._corner = param6;
         this.updateGraph();
      }
      
      public function drawRectWithBitmap(param1:int, param2:int, param3:Number, param4:BitmapData) : void
      {
         this._type = 1;
         this._lineSize = param1;
         this._lineColor = param2;
         this._lineAlpha = param3;
         this._fillBitmapData = param4;
         this.updateGraph();
      }
      
      public function drawEllipse(param1:int, param2:int, param3:Number, param4:int, param5:Number) : void
      {
         this._type = 2;
         this._lineSize = param1;
         this._lineColor = param2;
         this._lineAlpha = param3;
         this._fillColor = param4;
         this._fillAlpha = param5;
         this._corner = null;
         this.updateGraph();
      }
      
      public function drawRegularPolygon(param1:int, param2:int, param3:Number, param4:int, param5:Number, param6:int, param7:Number = 0, param8:Array = null) : void
      {
         this._type = 3;
         this._lineSize = param1;
         this._lineColor = param2;
         this._lineAlpha = param3;
         this._fillColor = param4;
         this._fillAlpha = param5;
         this._corner = null;
         this._sides = param6;
         this._startAngle = param7;
         this._distances = param8;
         this.updateGraph();
      }
      
      public function get distances() : Array
      {
         return this._distances;
      }
      
      public function set distances(param1:Array) : void
      {
         this._distances = param1;
         if(this._type == 3)
         {
            this.updateGraph();
         }
      }
      
      public function drawPolygon(param1:int, param2:int, param3:Number, param4:int, param5:Number, param6:PointList) : void
      {
         this._type = 4;
         this._lineSize = param1;
         this._lineColor = param2;
         this._lineAlpha = param3;
         this._fillColor = param4;
         this._fillAlpha = param5;
         this._corner = null;
         this._polygonPoints = param6;
         this.updateGraph();
      }
      
      public function clearGraphics() : void
      {
         if(Boolean(this._graphics))
         {
            this._type = 0;
            this._graphics.clear();
         }
      }
      
      private function updateGraph() : void
      {
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:int = 0;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         this.graphics;
         this._graphics.clear();
         var _loc1_:int = Math.ceil(this.width);
         var _loc2_:int = Math.ceil(this.height);
         if(_loc1_ == 0 || _loc2_ == 0)
         {
            return;
         }
         if(this._lineSize == 0)
         {
            this._graphics.lineStyle(0,0,0,true,LineScaleMode.NORMAL);
         }
         else
         {
            this._graphics.lineStyle(this._lineSize,this._lineColor,this._lineAlpha,true,LineScaleMode.NORMAL);
         }
         var _loc3_:Number = 0;
         if(this._lineSize > 0)
         {
            if(_loc1_ > 0)
            {
               _loc1_ -= this._lineSize;
            }
            if(_loc2_ > 0)
            {
               _loc2_ -= this._lineSize;
            }
            _loc3_ = this._lineSize * 0.5;
         }
         if(this._fillBitmapData != null)
         {
            this._graphics.beginBitmapFill(this._fillBitmapData);
         }
         else
         {
            this._graphics.beginFill(this._fillColor,this._fillAlpha);
         }
         if(this._type == 1)
         {
            if(Boolean(this._corner))
            {
               if(this._corner.length == 1)
               {
                  this._graphics.drawRoundRectComplex(_loc3_,_loc3_,_loc1_,_loc2_,int(this._corner[0]),int(this._corner[0]),int(this._corner[0]),int(this._corner[0]));
               }
               else
               {
                  this._graphics.drawRoundRectComplex(_loc3_,_loc3_,_loc1_,_loc2_,int(this._corner[0]),int(this._corner[1]),int(this._corner[2]),int(this._corner[3]));
               }
            }
            else
            {
               this._graphics.drawRect(_loc3_,_loc3_,_loc1_,_loc2_);
            }
         }
         else if(this._type == 2)
         {
            this._graphics.drawEllipse(_loc3_,_loc3_,_loc1_,_loc2_);
         }
         else if(this._type == 3 || this._type == 4)
         {
            if(this._type == 3)
            {
               if(!this._polygonPoints)
               {
                  this._polygonPoints = new PointList();
               }
               _loc4_ = Math.min(_width,_height) / 2;
               this._polygonPoints.length = this._sides;
               _loc5_ = ToolSet.DEG_TO_RAD * this._startAngle;
               _loc6_ = 2 * Math.PI / this._sides;
               _loc8_ = 0;
               while(_loc8_ < this._sides)
               {
                  if(Boolean(this._distances))
                  {
                     _loc7_ = Number(this._distances[_loc8_]);
                     if(isNaN(_loc7_))
                     {
                        _loc7_ = 1;
                     }
                  }
                  else
                  {
                     _loc7_ = 1;
                  }
                  _loc9_ = _loc4_ + _loc4_ * _loc7_ * Math.cos(_loc5_);
                  _loc10_ = _loc4_ + _loc4_ * _loc7_ * Math.sin(_loc5_);
                  this._polygonPoints.set(_loc8_,_loc9_,_loc10_);
                  _loc5_ += _loc6_;
                  _loc8_++;
               }
            }
            helperCmds.length = 0;
            helperCmds.push(GraphicsPathCommand.MOVE_TO);
            _loc8_ = 1;
            while(_loc8_ <= this._polygonPoints.length)
            {
               helperCmds.push(GraphicsPathCommand.LINE_TO);
               _loc8_++;
            }
            helperPointList.length = 0;
            helperPointList.addRange(this._polygonPoints);
            helperPointList.push3(this._polygonPoints,0);
            this._graphics.drawPath(helperCmds,helperPointList.rawList);
         }
         this._graphics.endFill();
      }
      
      public function replaceMe(param1:GObject) : void
      {
         if(!_parent)
         {
            throw new Error("parent not set");
         }
         param1.name = this.name;
         param1.alpha = this.alpha;
         param1.rotation = this.rotation;
         param1.visible = this.visible;
         param1.touchable = this.touchable;
         param1.grayed = this.grayed;
         param1.setXY(this.x,this.y);
         param1.setSize(this.width,this.height);
         var _loc2_:int = _parent.getChildIndex(this);
         _parent.addChildAt(param1,_loc2_);
         param1.relations.copyFrom(this.relations);
         _parent.removeChild(this,true);
      }
      
      public function addBeforeMe(param1:GObject) : void
      {
         if(_parent == null)
         {
            throw new Error("parent not set");
         }
         var _loc2_:int = _parent.getChildIndex(this);
         _parent.addChildAt(param1,_loc2_);
      }
      
      public function addAfterMe(param1:GObject) : void
      {
         if(_parent == null)
         {
            throw new Error("parent not set");
         }
         var _loc2_:int = _parent.getChildIndex(this);
         _loc2_++;
         _parent.addChildAt(param1,_loc2_);
      }
      
      public function setNativeObject(param1:DisplayObject) : void
      {
         this.delayCreateDisplayObject();
         Sprite(displayObject).addChild(param1);
      }
      
      private function delayCreateDisplayObject() : void
      {
         if(!displayObject)
         {
            createDisplayObject(new Sprite());
            if(Boolean(_parent))
            {
               _parent.childStateChanged(this);
            }
            handlePositionChanged();
            displayObject.alpha = this.alpha;
            displayObject.rotation = this.normalizeRotation;
            displayObject.visible = this.visible;
            Sprite(displayObject).mouseEnabled = this.touchable;
            Sprite(displayObject).mouseChildren = this.touchable;
         }
         else
         {
            Sprite(displayObject).graphics.clear();
            Sprite(displayObject).removeChildren();
            this._graphics = null;
         }
      }
      
      override protected function handleSizeChanged() : void
      {
         if(Boolean(this._graphics))
         {
            if(this._type != 0)
            {
               this.updateGraph();
            }
         }
      }
      
      override public function getProp(param1:int) : *
      {
         if(param1 == ObjectPropID.Color)
         {
            return this.color;
         }
         return super.getProp(param1);
      }
      
      override public function setProp(param1:int, param2:*) : void
      {
         if(param1 == ObjectPropID.Color)
         {
            this.color = param2;
         }
         else
         {
            super.setProp(param1,param2);
         }
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc5_:uint = 0;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc4_:String = param1.@type;
         if(Boolean(_loc4_) && _loc4_ != "empty")
         {
            createDisplayObject(new Sprite());
         }
         super.setup_beforeAdd(param1,param2);
         if(displayObject != null)
         {
            this._graphics = Sprite(this.displayObject).graphics;
            _loc3_ = param1.@lineSize;
            if(Boolean(_loc3_))
            {
               this._lineSize = parseInt(_loc3_);
            }
            _loc3_ = param1.@lineColor;
            if(Boolean(_loc3_))
            {
               _loc5_ = ToolSet.convertFromHtmlColor(_loc3_,true);
               this._lineColor = _loc5_ & 0xFFFFFF;
               this._lineAlpha = (_loc5_ >> 24 & 0xFF) / 255;
            }
            _loc3_ = param1.@fillColor;
            if(Boolean(_loc3_))
            {
               _loc5_ = ToolSet.convertFromHtmlColor(_loc3_,true);
               this._fillColor = _loc5_ & 0xFFFFFF;
               this._fillAlpha = (_loc5_ >> 24 & 0xFF) / 255;
            }
            _loc3_ = param1.@corner;
            if(Boolean(_loc3_))
            {
               this._corner = _loc3_.split(",");
            }
            if(_loc4_ == "rect")
            {
               this._type = 1;
            }
            else if(_loc4_ == "ellipse" || _loc4_ == "eclipse")
            {
               this._type = 2;
            }
            else if(_loc4_ == "regular_polygon")
            {
               this._type = 3;
               _loc3_ = param1.@sides;
               this._sides = parseInt(_loc3_);
               _loc3_ = param1.@startAngle;
               if(Boolean(_loc3_))
               {
                  this._startAngle = parseFloat(_loc3_);
               }
               _loc3_ = param1.@distances;
               if(Boolean(_loc3_))
               {
                  _loc6_ = _loc3_.split(",");
                  _loc7_ = int(_loc6_.length);
                  this._distances = [];
                  _loc8_ = 0;
                  while(_loc8_ < _loc7_)
                  {
                     if(Boolean(_loc6_[_loc8_]))
                     {
                        this._distances[_loc8_] = 1;
                     }
                     else
                     {
                        this._distances[_loc8_] = parseFloat(_loc6_[_loc8_]);
                     }
                     _loc8_++;
                  }
               }
            }
            else if(_loc4_ == "polygon")
            {
               this._type = 4;
               this._polygonPoints = new PointList();
               _loc3_ = param1.@points;
               if(Boolean(_loc3_))
               {
                  _loc6_ = _loc3_.split(",");
                  _loc7_ = int(_loc6_.length);
                  _loc8_ = 0;
                  while(_loc8_ < _loc7_)
                  {
                     this._polygonPoints.push(_loc6_[_loc8_],_loc6_[_loc8_ + 1]);
                     _loc8_ += 2;
                  }
               }
            }
            this.updateGraph();
         }
      }
   }
}

