// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.layer
{
   import flash.display.Bitmap;
   import mmo.play.ride.cache.keyframe.RidePetKeyFrameInfo_Movie;
   import mmo.play.ride.cache.layer.RidePetLayerInfo;
   import mmo.play.ride.cache.layer.RidePetLayerInfo_Movie;
   import mmo.play.ride.display.IRidePetLayerView;
   
   public class RidePetMovieLayer extends Bitmap implements IRidePetLayerView
   {
      
      private var _layerInfo:RidePetLayerInfo_Movie;
      
      private var _frameIndex:int;
      
      public function RidePetMovieLayer(param1:RidePetLayerInfo)
      {
         super();
         this._layerInfo = param1 as RidePetLayerInfo_Movie;
      }
      
      public function get layerInfo() : RidePetLayerInfo
      {
         return this._layerInfo;
      }
      
      public function play(param1:Boolean) : void
      {
         this.update(0);
      }
      
      public function update(param1:int) : void
      {
         this._frameIndex = param1;
         var _loc2_:RidePetKeyFrameInfo_Movie = this._layerInfo.getKeyFrameInfo(this._frameIndex) as RidePetKeyFrameInfo_Movie;
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.bitmapData != this.bitmapData)
         {
            this.bitmapData = _loc2_.bitmapData;
         }
         if(_loc2_.offsetX != this.x)
         {
            this.x = _loc2_.offsetX;
         }
         if(_loc2_.offsetY != this.y)
         {
            this.y = _loc2_.offsetY;
         }
      }
      
      public function dispose() : void
      {
         this._layerInfo = null;
      }
   }
}

