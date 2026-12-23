// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.classification
{
   import mmo.interfaces.ideal.pet.HypotheticalPetTerm;
   
   public class HypoTermInt extends HypotheticalPetTerm
   {
      
      private var _dataInt:int;
      
      public function HypoTermInt()
      {
         super();
      }
      
      protected function get data() : int
      {
         return this._dataInt;
      }
      
      override protected function setData(param1:String) : void
      {
         super.setData(param1);
         this._dataInt = parseInt(param1);
      }
   }
}

