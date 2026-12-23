// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.ridecard
{
   import mmo.common.DateUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class RideCard extends Material
   {
      
      private var _type:int;
      
      public function RideCard(param1:int, param2:String, param3:int, param4:int, param5:Boolean, param6:int, param7:int, param8:Boolean, param9:int, param10:String)
      {
         this._type = param3;
         super(param1,MaterialTypes.RIDE_CARD,param2,param7,param6,param8,param9,param5,param4,param10);
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      override public function get description() : String
      {
         var _loc1_:IMaterialService = null;
         var _loc2_:UserRideCard = null;
         var _loc3_:Date = null;
         if(this._type == RideCardTypes.Forever)
         {
            return super.description;
         }
         _loc1_ = ServiceContainer.getMaterialService(MaterialTypes.RIDE_CARD);
         if(_loc1_.hasMaterial(id))
         {
            _loc2_ = _loc1_.getMyMaterialById(id) as UserRideCard;
            if(_loc2_.endDate > DateUtil.getServerTime().time)
            {
               _loc3_ = new Date(_loc2_.endDate);
               return super.description + "。有效期至" + _loc3_.fullYear + "年" + (_loc3_.month + 1) + "月" + _loc3_.date + "日 " + this.toTwoNum(_loc3_.hours) + ":" + this.toTwoNum(_loc3_.minutes) + "。";
            }
            return super.description + "。有效期已过！";
         }
         return super.description;
      }
      
      private function toTwoNum(param1:int) : String
      {
         if(param1 < 10)
         {
            return "0" + param1;
         }
         return param1.toString();
      }
   }
}

