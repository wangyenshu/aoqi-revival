// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familymultifb
{
   public class FamilyMultiFbMemeberInfo
   {
      
      private var _isLeader:Boolean;
      
      private var _nickName:String;
      
      private var _battlePower:int;
      
      private var _userId:int;
      
      public function FamilyMultiFbMemeberInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : FamilyMultiFbMemeberInfo
      {
         var _loc2_:FamilyMultiFbMemeberInfo = new FamilyMultiFbMemeberInfo();
         _loc2_._isLeader = Boolean(param1.l);
         _loc2_._nickName = String(param1.n);
         _loc2_._battlePower = int(param1.z);
         _loc2_._userId = int(param1.ui);
         return _loc2_;
      }
      
      public function get isLeader() : Boolean
      {
         return this._isLeader;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function get battlePower() : int
      {
         return this._battlePower;
      }
      
      public function get userId() : int
      {
         return this._userId;
      }
   }
}

