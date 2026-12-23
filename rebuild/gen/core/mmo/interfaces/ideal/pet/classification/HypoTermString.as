// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.classification
{
   import mmo.interfaces.ideal.pet.HypotheticalPetTerm;
   
   public class HypoTermString extends HypotheticalPetTerm
   {
      
      private var _dataString:String;
      
      public function HypoTermString()
      {
         super();
      }
      
      protected function get data() : String
      {
         return this._dataString;
      }
      
      override protected function setData(param1:String) : void
      {
         super.setData(param1);
         this._dataString = param1;
      }
      
      public function toSeq() : String
      {
         return this.data;
      }
   }
}

