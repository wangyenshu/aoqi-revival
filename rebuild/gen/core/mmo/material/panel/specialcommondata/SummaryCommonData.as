// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.specialcommondata
{
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   
   public class SummaryCommonData extends MaterialCommonData
   {
      
      private var _data:Array;
      
      public function SummaryCommonData(param1:Array)
      {
         this._data = param1;
         super(MaterialTypes.SUMMARY);
      }
      
      public function get data() : Array
      {
         return this._data;
      }
   }
}

