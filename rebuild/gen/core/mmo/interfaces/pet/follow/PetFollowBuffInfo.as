// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.follow
{
   public class PetFollowBuffInfo
   {
      
      private var _raceId:int;
      
      private var _name:String;
      
      private var _buffId:int;
      
      private var _buffDesc:String;
      
      public function PetFollowBuffInfo(param1:int, param2:String, param3:int, param4:String)
      {
         super();
         this._raceId = param1;
         this._name = param2;
         this._buffId = param3;
         this._buffDesc = param4;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get buffId() : int
      {
         return this._buffId;
      }
      
      public function get buffDesc() : String
      {
         return this._buffDesc;
      }
   }
}

