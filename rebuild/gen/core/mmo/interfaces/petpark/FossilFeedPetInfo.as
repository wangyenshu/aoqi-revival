// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petpark
{
   public class FossilFeedPetInfo
   {
      
      public static const INIT_DATA:int = -1;
      
      private var _raceId:int;
      
      private var _feedPetId:int;
      
      private var _numHunger:int;
      
      public function FossilFeedPetInfo()
      {
         super();
         this._raceId = INIT_DATA;
         this._feedPetId = INIT_DATA;
         this._numHunger = INIT_DATA;
      }
      
      public function setInfo(param1:int, param2:int, param3:int) : void
      {
         this._raceId = param1;
         this._feedPetId = param2;
         this._numHunger = param3;
      }
      
      public function set raceId(param1:int) : void
      {
         this._raceId = param1;
      }
      
      public function set feedPetId(param1:int) : void
      {
         this._feedPetId = param1;
      }
      
      public function set numHunger(param1:int) : void
      {
         this._numHunger = param1;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get feedPetId() : int
      {
         return this._feedPetId;
      }
      
      public function get numHunger() : int
      {
         return this._numHunger;
      }
   }
}

