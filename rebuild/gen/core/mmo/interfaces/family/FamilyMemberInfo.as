// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.family
{
   public class FamilyMemberInfo
   {
      
      private var _userId:int;
      
      private var _nickName:String;
      
      private var _memberType:int;
      
      private var _todayContribution:int;
      
      private var _weekContribution:int;
      
      private var _totalContribution:int;
      
      private var _isOnline:Boolean;
      
      private var _lastLoginTime:Number;
      
      private var _maxBattlePower:int;
      
      private var _nickNameCard:String;
      
      public function FamilyMemberInfo(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:Boolean, param8:Number, param9:int, param10:String)
      {
         super();
         this._userId = param1;
         this._nickName = param2;
         this._memberType = param3;
         this._todayContribution = param4;
         this._weekContribution = param5;
         this._totalContribution = param6;
         this._isOnline = param7;
         this._lastLoginTime = param8;
         this._maxBattlePower = param9;
         this._nickNameCard = param10;
      }
      
      public function get userId() : int
      {
         return this._userId;
      }
      
      public function get name() : String
      {
         return this._nickName;
      }
      
      public function get memberType() : int
      {
         return this._memberType;
      }
      
      public function get todayContribution() : int
      {
         return this._todayContribution;
      }
      
      public function get weekContribution() : int
      {
         return this._weekContribution;
      }
      
      public function get totalContribution() : int
      {
         return this._totalContribution;
      }
      
      public function get isOnline() : Boolean
      {
         return this._isOnline;
      }
      
      public function get lastLoginTime() : Number
      {
         return this._lastLoginTime;
      }
      
      public function get maxBattlePower() : int
      {
         return this._maxBattlePower;
      }
      
      public function get nickNameCard() : String
      {
         return this._nickNameCard;
      }
   }
}

