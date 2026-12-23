// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride
{
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.play.ride.cache.RidePetResource;
   
   public class RidePetCreateParams
   {
      
      private var _petId:int;
      
      private var _callback:FunCallInfo;
      
      public function RidePetCreateParams(param1:int, param2:FunCallInfo)
      {
         super();
         this._petId = param1;
         this._callback = param2;
      }
      
      public function onGetPetResource(param1:RidePetResource) : void
      {
         var _loc2_:RidePet = new RidePet(param1);
         this._callback.apply([_loc2_]);
      }
   }
}

