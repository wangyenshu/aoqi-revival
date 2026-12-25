// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class QualityChecker extends BehalfChecker
   {
      
      private var _name:String;
      
      public function QualityChecker(param1:String)
      {
         super();
         this._name = param1;
      }
      
      override public function get name() : String
      {
         return this._name;
      }
      
      override protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         return param1.quality == this._name;
      }
   }
}

