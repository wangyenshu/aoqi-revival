// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.ridecard
{
   import mmo.common.DateUtil;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserRideCard extends UserMaterial
   {
      
      private var _endData:Number;
      
      public function UserRideCard(param1:Material, param2:int)
      {
         this._endData = param2;
         super(param1,MaterialTypes.RIDE_CARD,1,0);
      }
      
      override public function setQuantity(param1:int) : void
      {
         var _loc2_:int = this.isOverTime ? int(DateUtil.getServerTimeInMS() / 1000) : int(this._endData);
         this._endData = _loc2_ + param1;
         super.setQuantity(1);
      }
      
      public function get endDate() : Number
      {
         return this._endData * 1000;
      }
      
      public function get isOverTime() : Boolean
      {
         if(RideCard(material).type == RideCardTypes.Forever)
         {
            return false;
         }
         return DateUtil.getServerTime().time - this.endDate > 0;
      }
   }
}

