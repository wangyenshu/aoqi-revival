// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.fb
{
   public class FairyFbGateDefine
   {
      
      private var _fbId:int;
      
      private var _subId:int;
      
      private var _gateId:int;
      
      private var _gateMonsterList:Array;
      
      public function FairyFbGateDefine(param1:int, param2:int, param3:int, param4:Array)
      {
         super();
         this._fbId = param1;
         this._subId = param2;
         this._gateId = param3;
         this._gateMonsterList = param4;
      }
      
      public function get fbId() : int
      {
         return this._fbId;
      }
      
      public function get subId() : int
      {
         return this._subId;
      }
      
      public function get gateId() : int
      {
         return this._gateId;
      }
      
      public function get gateMonsterList() : Array
      {
         return this._gateMonsterList;
      }
   }
}

