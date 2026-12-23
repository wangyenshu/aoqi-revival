// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.ridesealcard
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class RideSealCard extends Material
   {
      
      private var _costDetailOfSingleUnseal:String;
      
      public function RideSealCard(param1:int, param2:String, param3:String, param4:int, param5:int, param6:String)
      {
         super(param1,MaterialTypes.RIDE_SEAL_CARD,param2,0,0,false,param4,false,param5,param3);
         this._costDetailOfSingleUnseal = param6;
      }
      
      public function get singleUnsealCost() : int
      {
         return int(this._costDetailOfSingleUnseal.split(":")[2]);
      }
   }
}

