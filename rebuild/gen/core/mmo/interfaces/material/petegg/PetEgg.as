// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.petegg
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class PetEgg extends Material
   {
      
      private var _des:String;
      
      private var _raceId:int;
      
      private var _rank:int;
      
      private var _dailyLimit:int;
      
      public function PetEgg(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:int, param8:Boolean, param9:Boolean, param10:int, param11:String)
      {
         super(param1,MaterialTypes.PET_EGG,param2,param7,param10,param8,param5,param9,param6,param11);
         this._des = param11;
         this._raceId = param4;
         this._rank = param3;
      }
      
      public function get des() : String
      {
         return this._des;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get rank() : int
      {
         return this._rank;
      }
   }
}

