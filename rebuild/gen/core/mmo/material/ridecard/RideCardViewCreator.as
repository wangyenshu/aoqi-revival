// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.ridecard
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class RideCardViewCreator extends ViewCreatorBase
   {
      
      public function RideCardViewCreator()
      {
         super(MaterialTypes.RIDE_CARD);
         this.viewPrefix = "mmo.ridecard.ridecard";
         this.viewUrl = "ride/ridecard/view";
      }
   }
}

