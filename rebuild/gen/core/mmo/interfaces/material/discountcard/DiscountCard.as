// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.discountcard
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class DiscountCard extends Material
   {
      
      private var _rate:int;
      
      private var _radix:int;
      
      public function DiscountCard(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:Boolean, param8:int, param9:Boolean, param10:int, param11:String)
      {
         this._radix = param4;
         this._rate = param3;
         super(param1,MaterialTypes.DISCOUNT_CARD,param2,param5,param6,param7,param8,param9,param10,param11);
      }
      
      public function get rate() : int
      {
         return this._rate;
      }
      
      public function get radix() : int
      {
         return this._radix;
      }
      
      public function get discount() : Number
      {
         return Number((this.rate / this.radix).toFixed(2));
      }
   }
}

