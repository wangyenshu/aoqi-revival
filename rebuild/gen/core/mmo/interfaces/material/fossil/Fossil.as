// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fossil
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class Fossil extends Material
   {
      
      private var _starLevel:int;
      
      private var _starExp:int;
      
      public function Fossil(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:Boolean, param8:int, param9:Boolean, param10:int, param11:String)
      {
         super(param1,MaterialTypes.FOSSIL,param2,param5,param6,param7,param8,param9,param10,param11);
         this._starLevel = param3;
         this._starExp = param4;
      }
      
      public function get starLevel() : int
      {
         return this._starLevel;
      }
      
      public function get starExp() : int
      {
         return this._starExp;
      }
   }
}

