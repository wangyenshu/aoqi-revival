// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class EraChecker extends BehalfChecker
   {
      
      private var SPEC_ELSE:String = "其他";
      
      private var _match:String;
      
      private var _higher:String;
      
      public function EraChecker(param1:String, param2:String)
      {
         super();
         this._match = param1;
         this._higher = param2;
      }
      
      override public function get name() : String
      {
         return this._match;
      }
      
      override protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         if(!param1.findSign(this._higher))
         {
            if(Boolean(param1.findSign(this._match)) || this._match == this.SPEC_ELSE)
            {
               return true;
            }
         }
         return false;
      }
   }
}

