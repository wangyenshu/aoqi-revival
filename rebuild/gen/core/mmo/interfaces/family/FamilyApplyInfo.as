// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.family
{
   public class FamilyApplyInfo
   {
      
      private var _userId:int;
      
      private var _nickName:String;
      
      private var _battlePower:int;
      
      private var _applyDate:Number;
      
      private var _nickNameCard:String;
      
      public function FamilyApplyInfo(param1:int, param2:String, param3:int, param4:Number, param5:String)
      {
         super();
         this._userId = param1;
         this._nickName = param2;
         this._battlePower = param3;
         this._applyDate = param4;
         this._nickNameCard = param5;
      }
      
      public function get userId() : int
      {
         return this._userId;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function get nickNameCard() : String
      {
         return this._nickNameCard;
      }
      
      public function get battlePower() : int
      {
         return this._battlePower;
      }
      
      public function get applyDate() : Number
      {
         return this._applyDate;
      }
   }
}

