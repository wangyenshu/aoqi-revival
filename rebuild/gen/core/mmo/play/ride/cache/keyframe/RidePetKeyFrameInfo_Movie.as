// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache.keyframe
{
   import flash.display.BitmapData;
   
   public class RidePetKeyFrameInfo_Movie extends RidePetKeyFrameInfo
   {
      
      private var _offsetX:int;
      
      private var _offsetY:int;
      
      private var _width:int;
      
      private var _height:int;
      
      private var _bitmapData:BitmapData;
      
      public function RidePetKeyFrameInfo_Movie(param1:int, param2:int)
      {
         super(param1,param2);
      }
      
      public static function create(param1:XML, param2:BitmapData) : RidePetKeyFrameInfo_Movie
      {
         var _loc3_:int = new int(param1.@index);
         var _loc4_:int = new int(param1.@duration);
         var _loc5_:RidePetKeyFrameInfo_Movie = new RidePetKeyFrameInfo_Movie(_loc3_,_loc4_);
         _loc5_._offsetX = new int(param1.@offsetX);
         _loc5_._offsetY = new int(param1.@offsetY);
         _loc5_._width = new int(param1.@width);
         _loc5_._height = new int(param1.@height);
         _loc5_._bitmapData = param2;
         return _loc5_;
      }
      
      public function get offsetX() : int
      {
         return this._offsetX;
      }
      
      public function get offsetY() : int
      {
         return this._offsetY;
      }
      
      public function get width() : int
      {
         return this._width;
      }
      
      public function get height() : int
      {
         return this._height;
      }
      
      public function get bitmapData() : BitmapData
      {
         return this._bitmapData;
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(Boolean(this._bitmapData))
         {
            this._bitmapData.dispose();
            this._bitmapData = null;
         }
      }
   }
}

