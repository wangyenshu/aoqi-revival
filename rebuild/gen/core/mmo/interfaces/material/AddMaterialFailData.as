// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   public class AddMaterialFailData
   {
      
      private var _materialTpyeIdData:MaterialTypeIdData;
      
      private var _resultCode:int;
      
      public function AddMaterialFailData(param1:int, param2:int, param3:int)
      {
         super();
         this._materialTpyeIdData = new MaterialTypeIdData(param1,param2);
         this._resultCode = param3;
      }
      
      public function get materialTpyeIdData() : MaterialTypeIdData
      {
         return this._materialTpyeIdData;
      }
      
      public function get resultCode() : int
      {
         return this._resultCode;
      }
      
      public function get resultConst() : ResultConst
      {
         return ResultConst.getResultConstById(this._resultCode);
      }
   }
}

