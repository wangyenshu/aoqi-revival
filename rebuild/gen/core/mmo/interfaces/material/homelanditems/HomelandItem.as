// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.homelanditems
{
   import mmo.interfaces.material.Material;
   
   public class HomelandItem extends Material
   {
      
      private var _type:String;
      
      public function HomelandItem(param1:int, param2:int, param3:String, param4:String, param5:int, param6:int, param7:Boolean, param8:int, param9:Boolean, param10:int, param11:String)
      {
         super(param1,param2,param3,param5,param6,param7,param8,param9,param10,param11);
         this._type = param4;
      }
      
      public function get type() : String
      {
         return this._type;
      }
   }
}

