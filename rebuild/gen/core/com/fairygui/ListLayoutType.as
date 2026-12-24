// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class ListLayoutType
   {
      
      public static const SingleColumn:int = 0;
      
      public static const SingleRow:int = 1;
      
      public static const FlowHorizontal:int = 2;
      
      public static const FlowVertical:int = 3;
      
      public static const Pagination:int = 4;
      
      public function ListLayoutType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "column":
               return SingleColumn;
            case "row":
               return SingleRow;
            case "flow_hz":
               return FlowHorizontal;
            case "flow_vt":
               return FlowVertical;
            case "pagination":
               return Pagination;
            default:
               return SingleColumn;
         }
      }
   }
}

