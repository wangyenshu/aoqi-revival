// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.evolve
{
   public class FairyEvolve
   {
      
      private var _targetId:int;
      
      private var _originId:int;
      
      private var _costGold:int;
      
      private var _needStuffs:Array;
      
      public function FairyEvolve(param1:int, param2:int, param3:int, param4:Array)
      {
         super();
         this._targetId = param1;
         this._originId = param2;
         this._costGold = param3;
         this._needStuffs = param4;
      }
      
      public function get targetId() : int
      {
         return this._targetId;
      }
      
      public function get originId() : int
      {
         return this._originId;
      }
      
      public function get costGold() : int
      {
         return this._costGold;
      }
      
      public function get needStuffs() : Array
      {
         return this._needStuffs;
      }
   }
}

