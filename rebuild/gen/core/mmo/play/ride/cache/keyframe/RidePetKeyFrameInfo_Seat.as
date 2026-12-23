// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache.keyframe
{
   import flash.geom.Matrix;
   
   public class RidePetKeyFrameInfo_Seat extends RidePetKeyFrameInfo
   {
      
      private var _matrix:Matrix;
      
      private var _visible:Boolean = true;
      
      public function RidePetKeyFrameInfo_Seat(param1:int, param2:int)
      {
         super(param1,param2);
      }
      
      public static function create(param1:XML) : RidePetKeyFrameInfo_Seat
      {
         var _loc2_:int = new int(param1.@index);
         var _loc3_:int = new int(param1.@duration);
         var _loc4_:String = param1.@matrix;
         var _loc5_:Array = _loc4_.split(",");
         var _loc6_:Matrix = new Matrix(new Number(_loc5_[0]),new Number(_loc5_[1]),new Number(_loc5_[2]),new Number(_loc5_[3]),new Number(_loc5_[4]),new Number(_loc5_[5]));
         var _loc7_:RidePetKeyFrameInfo_Seat = new RidePetKeyFrameInfo_Seat(_loc2_,_loc3_);
         _loc7_._matrix = _loc6_;
         _loc7_._visible = param1.@visible == "true" ? true : false;
         return _loc7_;
      }
      
      public function get matrix() : Matrix
      {
         return this._matrix;
      }
      
      public function get visible() : Boolean
      {
         return this._visible;
      }
      
      override public function dispose() : void
      {
         super.dispose();
         this._matrix = null;
      }
   }
}

