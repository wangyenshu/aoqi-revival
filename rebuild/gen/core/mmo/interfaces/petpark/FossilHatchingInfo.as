// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petpark
{
   public class FossilHatchingInfo
   {
      
      public static const LEVEL_ONE_LV:int = 1;
      
      public static const LEVEL_ONE_EXP:int = 0;
      
      private var _fossilId:int;
      
      private var _holeId:int;
      
      private var _raceId:int;
      
      private var _starLevel:int;
      
      private var _currentStarExp:int;
      
      private var _totalStarExp:int;
      
      private var _ultraStarLevel:int;
      
      private var _couldGet:Boolean;
      
      public function FossilHatchingInfo()
      {
         super();
      }
      
      public function setInfo(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:Boolean) : void
      {
         this._fossilId = param1;
         this._holeId = param2;
         this._raceId = param3;
         this._starLevel = param4;
         this._currentStarExp = param5;
         this._totalStarExp = param6;
         this._ultraStarLevel = param7;
         this._couldGet = param8;
      }
      
      public function set fossilId(param1:int) : void
      {
         this._fossilId = param1;
      }
      
      public function set holeId(param1:int) : void
      {
         this._holeId = param1;
      }
      
      public function set raceId(param1:int) : void
      {
         this._raceId = param1;
      }
      
      public function set starLevel(param1:int) : void
      {
         this._starLevel = param1;
      }
      
      public function set currentStarExp(param1:int) : void
      {
         this._currentStarExp = param1;
      }
      
      public function set totalStarExp(param1:int) : void
      {
         this._totalStarExp = param1;
      }
      
      public function set ultraStarLevel(param1:int) : void
      {
         this._ultraStarLevel = param1;
      }
      
      public function set couldGet(param1:Boolean) : void
      {
         this._couldGet = param1;
      }
      
      public function get fossilId() : int
      {
         return this._fossilId;
      }
      
      public function get holeId() : int
      {
         return this._holeId;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get starLevel() : int
      {
         return this._starLevel;
      }
      
      public function get currentStarExp() : int
      {
         return this._currentStarExp;
      }
      
      public function get totalStarExp() : int
      {
         return this._totalStarExp;
      }
      
      public function get ultraStarLevel() : int
      {
         return this._ultraStarLevel;
      }
      
      public function get couldGet() : Boolean
      {
         return this._couldGet;
      }
   }
}

