// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache.keyframe
{
   import mmo.interfaces.IDispose;
   
   public class RidePetKeyFrameInfo implements IDispose
   {
      
      private var _frameIndex:int;
      
      private var _duration:int;
      
      public function RidePetKeyFrameInfo(param1:int, param2:int)
      {
         super();
         this._frameIndex = param1;
         this._duration = param2;
      }
      
      public function get frameIndex() : int
      {
         return this._frameIndex;
      }
      
      public function get duration() : int
      {
         return this._duration;
      }
      
      public function dispose() : void
      {
      }
   }
}

