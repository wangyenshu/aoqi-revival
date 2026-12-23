// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.discountcard
{
   import mmo.common.DateUtil;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserDiscountCard extends UserMaterial
   {
      
      private var _userCardId:int;
      
      private var _endDate:Date;
      
      public function UserDiscountCard(param1:int, param2:Material, param3:int, param4:int)
      {
         this._userCardId = param1;
         this._endDate = new Date(param4 * 1000);
         super(param2,MaterialTypes.DISCOUNT_CARD,param3,0);
      }
      
      public function endDate() : Date
      {
         return this._endDate;
      }
      
      public function get userCardId() : int
      {
         return this._userCardId;
      }
      
      public function isOverDate() : Boolean
      {
         return DateUtil.getServerTimeInMS() > this._endDate.getTime();
      }
   }
}

