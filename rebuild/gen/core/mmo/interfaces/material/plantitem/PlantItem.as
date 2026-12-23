// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plantitem
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class PlantItem extends Material
   {
      
      private var _affectType:int;
      
      private var _affectValue:int;
      
      private var _limitType:int;
      
      private var _limitCeil:int;
      
      public function PlantItem(param1:int, param2:String, param3:int, param4:int, param5:int, param6:String, param7:int, param8:int)
      {
         var _loc9_:Boolean = param5 > 0;
         super(param1,MaterialTypes.PLANT_ITEM,param2,0,param5,false,param8,_loc9_,param7,param6);
         this._affectType = param3;
         this._affectValue = param4;
         this._limitType = 0;
         this._limitCeil = 0;
      }
      
      public function get plantItemId() : int
      {
         return this.id;
      }
      
      public function get affectType() : int
      {
         return this._affectType;
      }
      
      public function get affectValue() : int
      {
         return this._affectValue;
      }
      
      public function get limitType() : int
      {
         return this._limitType;
      }
      
      public function get limitCeil() : int
      {
         return this._limitCeil;
      }
      
      private function compileReference() : void
      {
         var _loc1_:PlantItemTypes = null;
      }
   }
}

