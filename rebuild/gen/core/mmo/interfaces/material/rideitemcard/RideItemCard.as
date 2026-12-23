// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.rideitemcard
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class RideItemCard extends Material
   {
      
      private var _expValue:int;
      
      private var _degree:int;
      
      private var _isRare:String;
      
      public function RideItemCard(param1:int, param2:String, param3:String, param4:int, param5:int, param6:int, param7:String)
      {
         super(param1,MaterialTypes.RIDE_ITEM_CARD,param2,0,0,false,param5,false,0,param3);
         this._expValue = param4;
         this._degree = param6;
         this._isRare = param7;
      }
      
      public function get expValue() : int
      {
         return this._expValue;
      }
      
      public function get degree() : int
      {
         return this._degree;
      }
      
      public function get isRare() : Boolean
      {
         return this._isRare == "true";
      }
      
      public function get type() : int
      {
         return this._expValue > 0 ? RideItemCardType.TYPE_OF_EXP : RideItemCardType.TYPE_OF_EVOLVE;
      }
   }
}

