// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.terms
{
   import mmo.interfaces.ideal.pet.classification.HypoTermArray;
   
   public class HypoPetTermGifted extends HypoTermArray
   {
      
      private static const VALUE_EACH_MAX:int = 80;
      
      private static const COEFFICIENT:Array = [1,1.25,1.5];
      
      public function HypoPetTermGifted()
      {
         super();
      }
      
      public function get level() : int
      {
         return 6;
      }
      
      public function get stars() : Array
      {
         return data.map(function(param1:int, ... rest):int
         {
            return param1 - 1;
         });
      }
      
      public function get values() : Array
      {
         return this.stars.map(function(param1:int, ... rest):int
         {
            return VALUE_EACH_MAX * COEFFICIENT[param1];
         });
      }
      
      override protected function convertArr(param1:String) : Array
      {
         return str2IntArray(param1,"#");
      }
      
      override public function fillObject(param1:Object) : void
      {
         param1["gt"] = this.level;
         param1["ip"] = this.values.join("#");
         param1["gps"] = this.stars.join("#");
      }
   }
}

