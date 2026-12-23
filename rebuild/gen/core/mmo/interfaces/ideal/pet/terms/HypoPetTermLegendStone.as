// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.terms
{
   import mmo.interfaces.ideal.pet.classification.HypoTermArray;
   
   public class HypoPetTermLegendStone extends HypoTermArray
   {
      
      public function HypoPetTermLegendStone()
      {
         super();
      }
      
      public function get defineIds() : Array
      {
         return data;
      }
      
      public function get level() : int
      {
         return 5;
      }
      
      override protected function convertArr(param1:String) : Array
      {
         return str2IntArray(param1,",");
      }
      
      public function toSeq() : String
      {
         return this.defineIds.map(function(param1:int, ... rest):String
         {
            return param1 + ":" + "2" + ":" + level;
         }).join(",");
      }
      
      override public function fillObject(param1:Object) : void
      {
         param1["lss"] = this.toSeq();
      }
   }
}

