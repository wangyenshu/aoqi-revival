// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.item
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class Item extends Material
   {
      
      private var _type:int;
      
      public function Item(param1:int, param2:String, param3:int, param4:int, param5:Boolean, param6:int, param7:int, param8:Boolean, param9:int, param10:String, param11:String = "")
      {
         super(param1,MaterialTypes.ITEM,param2,param7,param6,param8,param9,param5,param4,param10,param11);
         this._type = param3;
      }
      
      public function get type() : int
      {
         return this._type;
      }
   }
}

