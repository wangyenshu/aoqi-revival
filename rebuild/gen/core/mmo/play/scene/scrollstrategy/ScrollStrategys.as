// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.scrollstrategy
{
   public class ScrollStrategys
   {
      
      public function ScrollStrategys()
      {
         super();
      }
      
      public static function getLockCenterStrategy() : IScrollStrategy
      {
         return new RapidRollStrategy();
      }
      
      public static function getTrackCameraStrategy() : IScrollStrategy
      {
         return new TrackCameraStrategy();
      }
      
      public static function getRapidRollStrategy() : IScrollStrategy
      {
         return new RapidRollStrategy();
      }
   }
}

