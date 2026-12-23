// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petpark
{
   public class FossilIdentifiedInfo
   {
      
      public static const INIT_COULD_GET:Boolean = true;
      
      private var _fossilId:int;
      
      private var _sequenceId:int;
      
      private var _raceId:int;
      
      private var _ultraStarLevel:int;
      
      private var _couldGet:Boolean;
      
      private var _hasGotThisPet:Boolean;
      
      public function FossilIdentifiedInfo()
      {
         super();
      }
      
      public function setInfo(param1:int, param2:int, param3:int, param4:int = 0, param5:Boolean = true, param6:Boolean = true) : void
      {
         this._fossilId = param1;
         this._sequenceId = param2;
         this._raceId = param3;
         this._ultraStarLevel = param4;
         this._couldGet = param5;
         this._hasGotThisPet = param6;
      }
      
      public function get fossilId() : int
      {
         return this._fossilId;
      }
      
      public function get sequenceId() : int
      {
         return this._sequenceId;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get ultraStarLevel() : int
      {
         return this._ultraStarLevel;
      }
      
      public function get couldGet() : Boolean
      {
         return this._couldGet;
      }
      
      public function get hasGotThisPet() : Boolean
      {
         return this._hasGotThisPet;
      }
      
      public function set fossilId(param1:int) : void
      {
         this._fossilId = param1;
      }
      
      public function set sequenceId(param1:int) : void
      {
         this._sequenceId = param1;
      }
      
      public function set raceId(param1:int) : void
      {
         this._raceId = param1;
      }
      
      public function set ultraStarLevel(param1:int) : void
      {
         this._ultraStarLevel = param1;
      }
      
      public function set couldGet(param1:Boolean) : void
      {
         this._couldGet = param1;
      }
      
      public function set hasGotThisPet(param1:Boolean) : void
      {
         this._hasGotThisPet = param1;
      }
   }
}

