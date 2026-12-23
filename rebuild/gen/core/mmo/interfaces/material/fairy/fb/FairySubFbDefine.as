// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.fb
{
   public class FairySubFbDefine
   {
      
      private var _fbId:int;
      
      private var _subFbId:int;
      
      private var _subFbName:String;
      
      private var _costRes:int;
      
      private var _fairyBonus:String;
      
      private var _subFbBgId:int;
      
      private var _fightBgId:int;
      
      private var _maxGate:int;
      
      private var _gainExp:int;
      
      private var _condition:String;
      
      private var _gateList:Array;
      
      public function FairySubFbDefine(param1:int, param2:int, param3:String, param4:String, param5:int, param6:String, param7:int, param8:int, param9:int, param10:int, param11:Array)
      {
         super();
         this._fbId = param1;
         this._subFbId = param2;
         this._subFbName = param3;
         this._costRes = param5;
         this._fairyBonus = param6;
         this._subFbBgId = param7;
         this._fightBgId = param8;
         this._maxGate = param9;
         this._gainExp = param10;
         this._condition = param4;
         this._gateList = param11;
      }
      
      public function get gateList() : Array
      {
         return this._gateList;
      }
      
      public function get condition() : String
      {
         return this._condition;
      }
      
      public function get maxGate() : int
      {
         return this._maxGate;
      }
      
      public function get subFbBgId() : int
      {
         return this._subFbBgId;
      }
      
      public function get fightBgId() : int
      {
         return this._fightBgId;
      }
      
      public function get fbId() : int
      {
         return this._fbId;
      }
      
      public function get subFbId() : int
      {
         return this._subFbId;
      }
      
      public function get subFbName() : String
      {
         return this._subFbName;
      }
      
      public function get costRes() : int
      {
         return this._costRes;
      }
      
      public function get gainExp() : int
      {
         return this._gainExp;
      }
      
      public function get fairyBonus() : Array
      {
         var _loc1_:Array = this._fairyBonus.split(",");
         if(_loc1_[0] == "")
         {
            _loc1_ = [];
         }
         return _loc1_;
      }
   }
}

