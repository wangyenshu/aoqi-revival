// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.geometry
{
   import flash.geom.Point;
   import mmo.common.geometry.elemnet.Segment;
   import mmo.common.geometry.relations.ProjectTypes;
   
   public class GeometryUtil
   {
      
      public function GeometryUtil()
      {
         super();
      }
      
      public static function getProjectPoint(param1:Point, param2:Segment) : Point
      {
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc3_:Number = getSlopeBySegment(param2);
         if(_loc3_ == 0)
         {
            return new Point(param1.x,param2.pt1.y);
         }
         if(_loc3_ == Number.POSITIVE_INFINITY)
         {
            return new Point(param2.pt1.x,param1.y);
         }
         _loc4_ = param2.pt1.x;
         _loc5_ = param2.pt2.x;
         _loc6_ = param1.x;
         _loc7_ = param2.pt1.y;
         _loc8_ = param2.pt2.y;
         _loc9_ = param1.y;
         _loc10_ = _loc5_ - _loc4_;
         _loc11_ = _loc10_ * _loc10_;
         _loc12_ = _loc8_ - _loc7_;
         _loc13_ = _loc12_ * _loc12_;
         _loc14_ = _loc9_ - _loc7_;
         _loc15_ = (_loc4_ * _loc13_ + _loc6_ * _loc11_ + _loc14_ * _loc12_ * _loc10_) / (_loc11_ + _loc13_);
         _loc16_ = (_loc6_ - _loc15_) * _loc10_ / _loc12_ + _loc9_;
         return new Point(_loc15_,_loc16_);
      }
      
      public static function getProjectType(param1:Point, param2:Segment) : uint
      {
         var _loc3_:Point = getProjectPoint(param1,param2);
         return getProjectType2(_loc3_,param2);
      }
      
      public static function getProjectType2(param1:Point, param2:Segment) : uint
      {
         if(param2.pt1.x <= param1.x && param1.x <= param2.pt2.x || param2.pt2.x <= param1.x && param1.x < param2.pt1.x)
         {
            return ProjectTypes.PROJECT_ON_LINE;
         }
         if(Point.distance(param1,param2.pt1) <= Point.distance(param1,param2.pt2))
         {
            return ProjectTypes.PROJECT_ON_EXTNED_1;
         }
         return ProjectTypes.PROJECT_ON_EXTEND_2;
      }
      
      public static function getSlopeBySegment(param1:Segment) : Number
      {
         if(param1.pt2.x - param1.pt1.x != 0)
         {
            return (param1.pt2.y - param1.pt1.y) / (param1.pt2.x - param1.pt1.x);
         }
         return Number.POSITIVE_INFINITY;
      }
      
      public static function getSlopeByPoints(param1:Point, param2:Point) : Number
      {
         if(param2.x - param1.x != 0)
         {
            return (param2.y - param1.y) / (param2.x - param1.x);
         }
         return Number.POSITIVE_INFINITY;
      }
   }
}

