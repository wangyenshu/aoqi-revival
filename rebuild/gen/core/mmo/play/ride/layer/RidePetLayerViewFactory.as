// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.layer
{
   import mmo.play.ride.RidePetLayerTypes;
   import mmo.play.ride.cache.layer.RidePetLayerInfo;
   import mmo.play.ride.display.IRidePetLayerView;
   
   public class RidePetLayerViewFactory
   {
      
      public function RidePetLayerViewFactory()
      {
         super();
      }
      
      public static function createLayer(param1:RidePetLayerInfo) : IRidePetLayerView
      {
         var _loc2_:IRidePetLayerView = null;
         switch(param1.layerType)
         {
            case RidePetLayerTypes.MovieLayer:
               _loc2_ = new RidePetMovieLayer(param1);
               break;
            case RidePetLayerTypes.SeatLayer:
               _loc2_ = new RidePetSeatLayer(param1);
         }
         return _loc2_;
      }
   }
}

