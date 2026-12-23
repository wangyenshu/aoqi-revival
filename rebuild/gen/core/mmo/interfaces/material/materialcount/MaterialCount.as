// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.materialcount
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class MaterialCount extends Material
   {
      
      private var _approachMaterial:String;
      
      public function MaterialCount(param1:int, param2:String, param3:int, param4:String, param5:String)
      {
         super(param1,MaterialTypes.MATERIAL_COUNT,param2,param3,0,false,0,false,0,param4);
         this._approachMaterial = param5;
      }
      
      public function get approachMaterial() : String
      {
         return this._approachMaterial;
      }
   }
}

