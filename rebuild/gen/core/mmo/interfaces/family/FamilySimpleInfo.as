// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.family
{
   public class FamilySimpleInfo
   {
      
      private var _familyId:int;
      
      private var _displayId:int;
      
      private var _name:String;
      
      private var _level:int;
      
      private var _memberNum:int;
      
      private var _maxMemberNum:int;
      
      private var _chiefName:String;
      
      private var _isApplying:Boolean;
      
      private var _totalPower:int;
      
      private var _averagePower:int;
      
      private var _deltaRank:int;
      
      public function FamilySimpleInfo(param1:Object)
      {
         super();
         this._familyId = param1.f;
         this._displayId = param1.d;
         this._name = param1.n;
         this._level = param1.l;
         this._memberNum = param1.m;
         this._maxMemberNum = param1.a;
         this._chiefName = param1.p;
         this._totalPower = param1.s;
         this._averagePower = param1.v;
         this._deltaRank = param1.t;
         if(param1.hasOwnProperty("j"))
         {
            this._isApplying = param1.j;
         }
      }
      
      public function get familyId() : int
      {
         return this._familyId;
      }
      
      public function get displayId() : int
      {
         return this._displayId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get memberNum() : int
      {
         return this._memberNum;
      }
      
      public function get maxMemberNum() : int
      {
         return this._maxMemberNum;
      }
      
      public function get chiefName() : String
      {
         return this._chiefName;
      }
      
      public function get isApplying() : Boolean
      {
         return this._isApplying;
      }
      
      public function get totalPower() : int
      {
         return this._totalPower;
      }
      
      public function get averagePower() : int
      {
         return this._averagePower;
      }
      
      public function get deltaRank() : int
      {
         return this._deltaRank;
      }
   }
}

