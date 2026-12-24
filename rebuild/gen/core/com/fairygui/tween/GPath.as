// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.tween
{
   import com.fairygui.utils.PointList;
   import com.fairygui.utils.ToolSet;
   import flash.geom.Point;
   
   public class GPath
   {
      
      private static var helperList:Vector.<GPathPoint> = new Vector.<GPathPoint>();
      
      private static var helperPoints:PointList = new PointList();
      
      private static var helperPoint:Point = new Point();
      
      private var _segments:Vector.<Segment>;
      
      private var _points:PointList;
      
      private var _fullLength:Number;
      
      public function GPath()
      {
         super();
         this._segments = new Vector.<Segment>();
         this._points = new PointList();
      }
      
      public function get length() : Number
      {
         return this._fullLength;
      }
      
      public function create2(param1:GPathPoint, param2:GPathPoint, param3:GPathPoint = null, param4:GPathPoint = null) : void
      {
         helperList.length = 0;
         helperList.push(param1);
         helperList.push(param2);
         if(Boolean(param3))
         {
            helperList.push(param3);
         }
         if(Boolean(param4))
         {
            helperList.push(param4);
         }
         this.create(helperList);
      }
      
      public function create(param1:Vector.<GPathPoint>) : void
      {
         var _loc5_:GPathPoint = null;
         var _loc6_:Segment = null;
         this._segments.length = 0;
         this._points.length = 0;
         helperPoints.length = 0;
         this._fullLength = 0;
         var _loc2_:int = int(param1.length);
         if(_loc2_ == 0)
         {
            return;
         }
         var _loc3_:GPathPoint = param1[0];
         if(_loc3_.curveType == CurveType.CRSpline)
         {
            helperPoints.push(_loc3_.x,_loc3_.y);
         }
         var _loc4_:int = 1;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = param1[_loc4_];
            if(_loc3_.curveType != CurveType.CRSpline)
            {
               _loc6_ = new Segment();
               _loc6_.type = _loc3_.curveType;
               _loc6_.ptStart = this._points.length;
               if(_loc3_.curveType == CurveType.Straight)
               {
                  _loc6_.ptCount = 2;
                  this._points.push(_loc3_.x,_loc3_.y);
                  this._points.push(_loc5_.x,_loc5_.y);
               }
               else if(_loc3_.curveType == CurveType.Bezier)
               {
                  _loc6_.ptCount = 3;
                  this._points.push(_loc3_.x,_loc3_.y);
                  this._points.push(_loc5_.x,_loc5_.y);
                  this._points.push(_loc3_.control1_x,_loc3_.control1_y);
               }
               else if(_loc3_.curveType == CurveType.CubicBezier)
               {
                  _loc6_.ptCount = 4;
                  this._points.push(_loc3_.x,_loc3_.y);
                  this._points.push(_loc5_.x,_loc5_.y);
                  this._points.push(_loc3_.control1_x,_loc3_.control1_y);
                  this._points.push(_loc3_.control2_x,_loc3_.control2_y);
               }
               _loc6_.length = ToolSet.distance(_loc3_.x,_loc3_.y,_loc5_.x,_loc5_.y);
               this._fullLength += _loc6_.length;
               this._segments.push(_loc6_);
            }
            if(_loc5_.curveType != CurveType.CRSpline)
            {
               if(helperPoints.length > 0)
               {
                  helperPoints.push(_loc5_.x,_loc5_.y);
                  this.createSplineSegment();
               }
            }
            else
            {
               helperPoints.push(_loc5_.x,_loc5_.y);
            }
            _loc3_ = _loc5_;
            _loc4_++;
         }
         if(helperPoints.length > 1)
         {
            this.createSplineSegment();
         }
      }
      
      private function createSplineSegment() : void
      {
         var _loc1_:int = helperPoints.length;
         helperPoints.insert3(0,helperPoints,0);
         helperPoints.push3(helperPoints,_loc1_);
         helperPoints.push3(helperPoints,_loc1_);
         _loc1_ += 3;
         var _loc2_:Segment = new Segment();
         _loc2_.type = CurveType.CRSpline;
         _loc2_.ptStart = this._points.length;
         _loc2_.ptCount = _loc1_;
         this._points.addRange(helperPoints);
         _loc2_.length = 0;
         var _loc3_:int = 1;
         while(_loc3_ < _loc1_)
         {
            _loc2_.length += ToolSet.distance(helperPoints.get_x(_loc3_ - 1),helperPoints.get_y(_loc3_ - 1),helperPoints.get_x(_loc3_),helperPoints.get_y(_loc3_));
            _loc3_++;
         }
         this._fullLength += _loc2_.length;
         this._segments.push(_loc2_);
         helperPoints.length = 0;
      }
      
      public function clear() : void
      {
         this._segments.length = 0;
         this._points.length = 0;
      }
      
      public function getPointAt(param1:Number, param2:Point = null) : Point
      {
         var _loc4_:Segment = null;
         if(param2 == null)
         {
            param2 = new Point();
         }
         else
         {
            param2.setTo(0,0);
         }
         param1 = ToolSet.clamp01(param1);
         var _loc3_:int = int(this._segments.length);
         if(_loc3_ == 0)
         {
            return param2;
         }
         if(param1 == 1)
         {
            _loc4_ = this._segments[_loc3_ - 1];
            if(_loc4_.type == CurveType.Straight)
            {
               param2.x = ToolSet.lerp(this._points.get_x(_loc4_.ptStart),this._points.get_x(_loc4_.ptStart + 1),param1);
               param2.y = ToolSet.lerp(this._points.get_y(_loc4_.ptStart),this._points.get_y(_loc4_.ptStart + 1),param1);
               return param2;
            }
            if(_loc4_.type == CurveType.Bezier || _loc4_.type == CurveType.CubicBezier)
            {
               return this.onBezierCurve(_loc4_.ptStart,_loc4_.ptCount,param1,param2);
            }
            return this.onCRSplineCurve(_loc4_.ptStart,_loc4_.ptCount,param1,param2);
         }
         var _loc5_:Number = param1 * this._fullLength;
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_)
         {
            _loc4_ = this._segments[_loc6_];
            _loc5_ -= _loc4_.length;
            if(_loc5_ < 0)
            {
               param1 = 1 + _loc5_ / _loc4_.length;
               if(_loc4_.type == CurveType.Straight)
               {
                  param2.x = ToolSet.lerp(this._points.get_x(_loc4_.ptStart),this._points.get_x(_loc4_.ptStart + 1),param1);
                  param2.y = ToolSet.lerp(this._points.get_y(_loc4_.ptStart),this._points.get_y(_loc4_.ptStart + 1),param1);
               }
               else if(_loc4_.type == CurveType.Bezier || _loc4_.type == CurveType.CubicBezier)
               {
                  param2 = this.onBezierCurve(_loc4_.ptStart,_loc4_.ptCount,param1,param2);
               }
               else
               {
                  param2 = this.onCRSplineCurve(_loc4_.ptStart,_loc4_.ptCount,param1,param2);
               }
               break;
            }
            _loc6_++;
         }
         return param2;
      }
      
      public function get segmentCount() : int
      {
         return this._segments.length;
      }
      
      public function getSegment(param1:int) : Object
      {
         return this._segments[param1];
      }
      
      public function getAnchorsInSegment(param1:int, param2:PointList = null) : PointList
      {
         if(param2 == null)
         {
            param2 = new PointList();
         }
         var _loc3_:Segment = this._segments[param1];
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.ptCount)
         {
            param2.push3(this._points,_loc3_.ptStart + _loc4_);
            _loc4_++;
         }
         return param2;
      }
      
      public function getPointsInSegment(param1:int, param2:Number, param3:Number, param4:PointList = null, param5:Vector.<Number> = null, param6:Number = 0.1) : PointList
      {
         var _loc8_:Function = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Number = NaN;
         if(param4 == null)
         {
            param4 = new PointList();
         }
         if(param5 != null)
         {
            param5.push(param2);
         }
         var _loc7_:Segment = this._segments[param1];
         if(_loc7_.type == CurveType.Straight)
         {
            param4.push(ToolSet.lerp(this._points.get_x(_loc7_.ptStart),this._points.get_x(_loc7_.ptStart + 1),param2),ToolSet.lerp(this._points.get_y(_loc7_.ptStart),this._points.get_y(_loc7_.ptStart + 1),param2));
            param4.push(ToolSet.lerp(this._points.get_x(_loc7_.ptStart),this._points.get_x(_loc7_.ptStart + 1),param3),ToolSet.lerp(this._points.get_y(_loc7_.ptStart),this._points.get_y(_loc7_.ptStart + 1),param3));
         }
         else
         {
            if(_loc7_.type == CurveType.Bezier || _loc7_.type == CurveType.CubicBezier)
            {
               _loc8_ = this.onBezierCurve;
            }
            else
            {
               _loc8_ = this.onCRSplineCurve;
            }
            param4.push2(_loc8_(_loc7_.ptStart,_loc7_.ptCount,param2,helperPoint));
            _loc9_ = Math.min(_loc7_.length * param6,50);
            _loc10_ = 0;
            while(_loc10_ <= _loc9_)
            {
               _loc11_ = _loc10_ / _loc9_;
               if(_loc11_ > param2 && _loc11_ < param3)
               {
                  param4.push2(_loc8_(_loc7_.ptStart,_loc7_.ptCount,_loc11_,helperPoint));
                  if(param5 != null)
                  {
                     param5.push(_loc11_);
                  }
               }
               _loc10_++;
            }
            param4.push2(_loc8_(_loc7_.ptStart,_loc7_.ptCount,param3,helperPoint));
         }
         if(param5 != null)
         {
            param5.push(param3);
         }
         return param4;
      }
      
      public function getAllPoints(param1:PointList = null, param2:Vector.<Number> = null, param3:Number = 0.1) : PointList
      {
         if(param1 == null)
         {
            param1 = new PointList();
         }
         var _loc4_:int = int(this._segments.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            this.getPointsInSegment(_loc5_,0,1,param1,param2,param3);
            _loc5_++;
         }
         return param1;
      }
      
      public function findSegmentNear(param1:Number, param2:Number) : int
      {
         var _loc5_:Number = NaN;
         var _loc8_:Segment = null;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:int = 0;
         var _loc3_:int = int(this._segments.length);
         var _loc4_:Number = int.MAX_VALUE;
         var _loc6_:int = -1;
         var _loc7_:int = 0;
         while(_loc7_ < _loc3_)
         {
            _loc8_ = this._segments[_loc7_];
            if(_loc8_.type == CurveType.Straight)
            {
               _loc9_ = this._points.get_x(_loc8_.ptStart);
               _loc10_ = this._points.get_y(_loc8_.ptStart);
               _loc11_ = this._points.get_x(_loc8_.ptStart + 1);
               _loc12_ = this._points.get_y(_loc8_.ptStart + 1);
               _loc13_ = _loc12_ - _loc10_;
               _loc14_ = _loc9_ - _loc11_;
               _loc15_ = _loc11_ * _loc10_ - _loc9_ * _loc12_;
               _loc5_ = ToolSet.pointLineDistance(param1,param2,_loc9_,_loc10_,_loc11_,_loc12_,true);
               if(_loc5_ < _loc4_)
               {
                  _loc4_ = _loc5_;
                  _loc6_ = _loc7_;
               }
            }
            else
            {
               helperPoints.length = 0;
               this.getPointsInSegment(_loc7_,0,1,helperPoints);
               _loc16_ = 0;
               while(_loc16_ < helperPoints.length)
               {
                  _loc5_ = ToolSet.distance(helperPoints.get_x(_loc16_),helperPoints.get_y(_loc16_),param1,param2);
                  if(_loc5_ < _loc4_)
                  {
                     _loc4_ = _loc5_;
                     _loc6_ = _loc7_;
                  }
                  _loc16_++;
               }
            }
            _loc7_++;
         }
         return _loc6_;
      }
      
      private function onCRSplineCurve(param1:int, param2:int, param3:Number, param4:Point) : Point
      {
         var _loc5_:int = Math.floor(param3 * (param2 - 4)) + param1;
         var _loc6_:Number = this._points.get_x(_loc5_);
         var _loc7_:Number = this._points.get_y(_loc5_);
         var _loc8_:Number = this._points.get_x(_loc5_ + 1);
         var _loc9_:Number = this._points.get_y(_loc5_ + 1);
         var _loc10_:Number = this._points.get_x(_loc5_ + 2);
         var _loc11_:Number = this._points.get_y(_loc5_ + 2);
         var _loc12_:Number = this._points.get_x(_loc5_ + 3);
         var _loc13_:Number = this._points.get_y(_loc5_ + 3);
         var _loc14_:Number = param3 == 1 ? 1 : ToolSet.repeat(param3 * (param2 - 4),1);
         var _loc15_:Number = ((-_loc14_ + 2) * _loc14_ - 1) * _loc14_ * 0.5;
         var _loc16_:Number = ((3 * _loc14_ - 5) * _loc14_ * _loc14_ + 2) * 0.5;
         var _loc17_:Number = ((-3 * _loc14_ + 4) * _loc14_ + 1) * _loc14_ * 0.5;
         var _loc18_:Number = (_loc14_ - 1) * _loc14_ * _loc14_ * 0.5;
         param4.x = _loc6_ * _loc15_ + _loc8_ * _loc16_ + _loc10_ * _loc17_ + _loc12_ * _loc18_;
         param4.y = _loc7_ * _loc15_ + _loc9_ * _loc16_ + _loc11_ * _loc17_ + _loc13_ * _loc18_;
         return param4;
      }
      
      private function onBezierCurve(param1:int, param2:int, param3:Number, param4:Point) : Point
      {
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc5_:Number = 1 - param3;
         var _loc6_:Number = this._points.get_x(param1);
         var _loc7_:Number = this._points.get_y(param1);
         var _loc8_:Number = this._points.get_x(param1 + 1);
         var _loc9_:Number = this._points.get_y(param1 + 1);
         var _loc10_:Number = this._points.get_x(param1 + 2);
         var _loc11_:Number = this._points.get_y(param1 + 2);
         if(param2 == 4)
         {
            _loc12_ = this._points.get_x(param1 + 3);
            _loc13_ = this._points.get_y(param1 + 3);
            param4.x = _loc5_ * _loc5_ * _loc5_ * _loc6_ + 3 * _loc5_ * _loc5_ * param3 * _loc10_ + 3 * _loc5_ * param3 * param3 * _loc12_ + param3 * param3 * param3 * _loc8_;
            param4.y = _loc5_ * _loc5_ * _loc5_ * _loc7_ + 3 * _loc5_ * _loc5_ * param3 * _loc11_ + 3 * _loc5_ * param3 * param3 * _loc13_ + param3 * param3 * param3 * _loc9_;
         }
         else
         {
            param4.x = _loc5_ * _loc5_ * _loc6_ + 2 * _loc5_ * param3 * _loc10_ + param3 * param3 * _loc8_;
            param4.y = _loc5_ * _loc5_ * _loc7_ + 2 * _loc5_ * param3 * _loc11_ + param3 * param3 * _loc9_;
         }
         return param4;
      }
   }
}

class Segment
{
   
   public var type:int;
   
   public var length:Number;
   
   public var ptStart:int;
   
   public var ptCount:int;
   
   public function Segment()
   {
      super();
   }
}
