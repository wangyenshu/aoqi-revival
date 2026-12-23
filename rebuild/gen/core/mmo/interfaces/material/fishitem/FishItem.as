// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fishitem
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class FishItem extends Material
   {
      
      private var _affectType:int;
      
      private var _affectValue:String;
      
      public function FishItem(param1:int, param2:String, param3:int, param4:String, param5:int, param6:String, param7:int, param8:int)
      {
         var _loc9_:Boolean = param5 > 0;
         super(param1,MaterialTypes.FISH_ITEM,param2,0,param5,false,param8,_loc9_,param7,param6);
         this._affectType = param3;
         this._affectValue = param4;
      }
      
      public function get fishItemId() : int
      {
         return this.id;
      }
      
      public function get affectType() : int
      {
         return this._affectType;
      }
      
      public function get affectValue() : String
      {
         return this._affectValue;
      }
      
      private function compileReference() : void
      {
         var _loc1_:FishItemTypes = null;
      }
   }
}

