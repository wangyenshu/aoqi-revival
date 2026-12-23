// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.geometry.elemnet
{
   import flash.geom.Point;
   
   public class Segment
   {
      
      public var pt1:Point;
      
      public var pt2:Point;
      
      public function Segment(param1:Point, param2:Point)
      {
         super();
         this.pt1 = param1;
         this.pt2 = param2;
      }
      
      public function get length() : Number
      {
         return Point.distance(this.pt1,this.pt2);
      }
   }
}

