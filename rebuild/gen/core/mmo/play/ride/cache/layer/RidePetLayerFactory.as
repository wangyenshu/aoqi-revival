// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache.layer
{
   import mmo.play.ride.RidePetLayerTypes;
   
   public class RidePetLayerFactory
   {
      
      public function RidePetLayerFactory()
      {
         super();
      }
      
      public static function getLayer(param1:XML) : RidePetLayerInfo
      {
         var _loc4_:RidePetLayerInfo = null;
         var _loc2_:int = new int(param1.@layerIndex);
         var _loc3_:String = param1.@type;
         switch(_loc3_)
         {
            case RidePetLayerTypes.MovieLayer:
               _loc4_ = new RidePetLayerInfo_Movie(_loc2_,param1);
               break;
            case RidePetLayerTypes.SeatLayer:
               _loc4_ = new RidePetLayerInfo_Seat(_loc2_,param1);
         }
         return _loc4_;
      }
   }
}

