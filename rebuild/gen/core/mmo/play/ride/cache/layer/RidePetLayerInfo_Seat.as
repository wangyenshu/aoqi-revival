// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache.layer
{
   import mmo.play.ride.RidePetLayerTypes;
   import mmo.play.ride.cache.keyframe.RidePetKeyFrameInfo_Seat;
   
   public class RidePetLayerInfo_Seat extends RidePetLayerInfo
   {
      
      private var _seatIndex:int;
      
      public function RidePetLayerInfo_Seat(param1:int, param2:XML)
      {
         super(param1,RidePetLayerTypes.SeatLayer,param2);
      }
      
      public function get seatIndex() : int
      {
         return this._seatIndex;
      }
      
      override protected function processLayer() : void
      {
         var _loc2_:XML = null;
         var _loc3_:RidePetKeyFrameInfo_Seat = null;
         this._seatIndex = new int(this._layerXml.@seatIndex);
         var _loc1_:XMLList = this._layerXml.TimeLine.KeyFrame;
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = RidePetKeyFrameInfo_Seat.create(_loc2_);
            this._keyFrameMap[_loc3_.frameIndex] = _loc3_;
            this._keyFrameList.push(_loc3_);
         }
         this.onProcessed();
      }
   }
}

