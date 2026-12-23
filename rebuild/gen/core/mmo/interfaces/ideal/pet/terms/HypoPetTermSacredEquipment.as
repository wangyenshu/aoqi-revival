// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.terms
{
   import mmo.interfaces.ideal.pet.IdealPetEraTemplate;
   import mmo.interfaces.ideal.pet.classification.HypoTermString;
   
   public class HypoPetTermSacredEquipment extends HypoTermString
   {
      
      public function HypoPetTermSacredEquipment()
      {
         super();
      }
      
      override public function toSeq() : String
      {
         if(eraTemplate == IdealPetEraTemplate.SACRED_EQUIPMENT_COMMON)
         {
            return data + "|0:1";
         }
         return data;
      }
      
      override public function fillObject(param1:Object) : void
      {
         param1["shenjue"] = this.toSeq();
      }
   }
}

