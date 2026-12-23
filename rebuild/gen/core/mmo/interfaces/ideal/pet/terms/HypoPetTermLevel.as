// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.terms
{
   import mmo.interfaces.ideal.pet.classification.HypoTermInt;
   
   public class HypoPetTermLevel extends HypoTermInt
   {
      
      public function HypoPetTermLevel()
      {
         super();
      }
      
      public function get value() : int
      {
         return data;
      }
      
      override public function fillObject(param1:Object) : void
      {
         param1["lv"] = this.value;
      }
   }
}

