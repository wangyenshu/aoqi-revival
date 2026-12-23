// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.land.data
{
   public class LandRecord
   {
      
      private var _areaName:String;
      
      private var _firstLand:Boolean;
      
      public function LandRecord(param1:String, param2:Boolean)
      {
         super();
         this._areaName = param1;
         this._firstLand = param2;
      }
      
      public function get areaName() : String
      {
         return this._areaName;
      }
      
      public function get firstLand() : Boolean
      {
         return this._firstLand;
      }
   }
}

