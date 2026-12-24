// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class ProgressTitleType
   {
      
      public static const Percent:int = 0;
      
      public static const ValueAndMax:int = 1;
      
      public static const Value:int = 2;
      
      public static const Max:int = 3;
      
      public function ProgressTitleType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "percent":
               return Percent;
            case "valueAndmax":
               return ValueAndMax;
            case "value":
               return Value;
            case "max":
               return Max;
            default:
               return Percent;
         }
      }
   }
}

