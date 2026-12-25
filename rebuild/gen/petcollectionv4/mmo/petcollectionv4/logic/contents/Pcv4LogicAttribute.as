// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.logic.contents
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class Pcv4LogicAttribute extends Pcv4LogicBase
   {
      
      public function Pcv4LogicAttribute(param1:String)
      {
         super(param1);
      }
      
      override protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         return param1.hasAttribute(parseInt(params));
      }
   }
}

