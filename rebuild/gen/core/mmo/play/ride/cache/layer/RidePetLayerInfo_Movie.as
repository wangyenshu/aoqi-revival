// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache.layer
{
   import flash.display.BitmapData;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import mmo.play.ride.RidePetLayerTypes;
   import mmo.play.ride.cache.keyframe.RidePetKeyFrameInfo_Movie;
   
   public class RidePetLayerInfo_Movie extends RidePetLayerInfo
   {
      
      public function RidePetLayerInfo_Movie(param1:int, param2:XML)
      {
         super(param1,RidePetLayerTypes.MovieLayer,param2);
      }
      
      override protected function processLayer() : void
      {
         var _loc2_:BitmapData = null;
         var _loc4_:XML = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:String = null;
         var _loc10_:RidePetKeyFrameInfo_Movie = null;
         var _loc11_:Rectangle = null;
         var _loc1_:Object = {};
         var _loc3_:XMLList = this._layerXml.TimeLine.KeyFrame;
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = new int(_loc4_.@x);
            _loc6_ = new int(_loc4_.@y);
            _loc7_ = new int(_loc4_.@width);
            _loc8_ = new int(_loc4_.@height);
            _loc9_ = _loc5_ + "_" + _loc6_ + "_" + _loc7_ + "_" + _loc8_;
            _loc2_ = _loc1_[_loc9_];
            if(_loc2_ == null)
            {
               _loc2_ = new BitmapData(_loc7_,_loc8_,true,0);
               _loc11_ = new Rectangle(_loc5_,_loc6_,_loc7_,_loc8_);
               _loc2_.copyPixels(this._spriteSheet,_loc11_,new Point());
               _loc1_[_loc9_] = _loc2_;
            }
            _loc10_ = RidePetKeyFrameInfo_Movie.create(_loc4_,_loc2_);
            this._keyFrameMap[_loc10_.frameIndex] = _loc10_;
            this._keyFrameList.push(_loc10_);
         }
         this.onProcessed();
      }
   }
}

