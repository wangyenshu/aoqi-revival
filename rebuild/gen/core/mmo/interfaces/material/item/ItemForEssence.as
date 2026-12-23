// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.item
{
   public class ItemForEssence extends Item
   {
      
      private var _raceIds:Array;
      
      public function ItemForEssence(param1:int, param2:String, param3:int, param4:int, param5:Boolean, param6:int, param7:int, param8:Boolean, param9:int, param10:String, param11:Array, param12:String = "")
      {
         super(param1,param2,param3,param4,param5,param6,param7,param8,param9,param10,param12);
         this._raceIds = param11;
      }
      
      public function get raceIds() : Array
      {
         return this._raceIds;
      }
   }
}

