// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.classification
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ideal.pet.HypotheticalPetTerm;
   
   public class HypoTermArray extends HypotheticalPetTerm
   {
      
      private var _dataArray:Array;
      
      public function HypoTermArray()
      {
         super();
      }
      
      protected function get data() : Array
      {
         return this._dataArray.concat();
      }
      
      override protected function setData(param1:String) : void
      {
         super.setData(param1);
         this._dataArray = this.convertArr(param1);
      }
      
      protected function convertArr(param1:String) : Array
      {
         throw new Error("convertArr must be rewritten in HypoTermArray");
      }
      
      protected function str2IntArray(param1:String, param2:String) : Array
      {
         return StringUtil.split2IntegerArray(param1,param2);
      }
   }
}

