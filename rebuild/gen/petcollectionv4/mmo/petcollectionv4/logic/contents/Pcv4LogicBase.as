// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.logic.contents
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.petcollectionv4.logic.IPcv4Logic;
   
   public class Pcv4LogicBase implements IPcv4Logic
   {
      
      private var _params:String;
      
      public function Pcv4LogicBase(param1:String)
      {
         super();
         this._params = param1;
      }
      
      protected function get params() : String
      {
         return this._params;
      }
      
      public function using() : Boolean
      {
         return true;
      }
      
      public function output(param1:*) : Boolean
      {
         if(param1 is PetDictionaryDataItem)
         {
            return this.accept(param1);
         }
         return true;
      }
      
      protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         return true;
      }
   }
}

