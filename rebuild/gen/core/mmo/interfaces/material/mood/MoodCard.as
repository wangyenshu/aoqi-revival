// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.mood
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class MoodCard extends Material
   {
      
      private var _moodId:int;
      
      private var _days:int;
      
      public function MoodCard(param1:int, param2:int, param3:String, param4:int, param5:String)
      {
         this._moodId = param2;
         this._days = param4;
         super(param1,MaterialTypes.MOOD_CARD,param3,0,0,false,1,false,0,param5);
      }
      
      public function get moodId() : int
      {
         return this._moodId;
      }
      
      public function get days() : int
      {
         return this._days;
      }
   }
}

