// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.display
{
   import mmo.interfaces.IDispose;
   import mmo.play.ride.cache.layer.RidePetLayerInfo;
   
   public interface IRidePetLayerView extends IDispose
   {
      
      function get layerInfo() : RidePetLayerInfo;
      
      function play(param1:Boolean) : void;
      
      function update(param1:int) : void;
   }
}

