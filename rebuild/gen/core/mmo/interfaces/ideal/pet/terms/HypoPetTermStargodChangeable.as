// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.terms
{
   import mmo.interfaces.ideal.pet.classification.HypoTermInt;
   
   public class HypoPetTermStargodChangeable extends HypoTermInt
   {
      
      public function HypoPetTermStargodChangeable()
      {
         super();
      }
      
      public function get defineId() : int
      {
         return data;
      }
      
      public function isDefault() : Boolean
      {
         return this.defineId == HypoPetTermStargod.DEFAULT_C_GOLD || this.defineId == HypoPetTermStargod.DEFAULT_C_RED;
      }
   }
}

