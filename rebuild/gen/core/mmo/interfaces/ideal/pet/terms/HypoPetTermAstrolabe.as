// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.terms
{
   import mmo.interfaces.ideal.pet.classification.HypoTermString;
   
   public class HypoPetTermAstrolabe extends HypoTermString
   {
      
      public function HypoPetTermAstrolabe()
      {
         super();
      }
      
      override public function fillObject(param1:Object) : void
      {
         param1["astrolabe"] = data;
      }
   }
}

