// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familymultifb
{
   public class FamilyMultiFbMyGroupInfo
   {
      
      private var _groupId:int;
      
      private var _fbId:int;
      
      private var _leaderNickName:String = "迷之队长";
      
      private var _isAutoChallenge:Boolean;
      
      private var _memberList:Array;
      
      private var _memberCount:int;
      
      public function FamilyMultiFbMyGroupInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : FamilyMultiFbMyGroupInfo
      {
         var _loc5_:Object = null;
         var _loc6_:FamilyMultiFbMemeberInfo = null;
         var _loc2_:FamilyMultiFbMyGroupInfo = new FamilyMultiFbMyGroupInfo();
         _loc2_._groupId = int(param1.i);
         _loc2_._fbId = int(param1.f);
         _loc2_._isAutoChallenge = Boolean(param1.a);
         _loc2_._memberList = [];
         _loc2_._memberCount = 0;
         var _loc3_:Array = param1.ml;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc3_[_loc4_];
            if(_loc5_ == null)
            {
               _loc2_._memberList.push(null);
            }
            else
            {
               _loc6_ = FamilyMultiFbMemeberInfo.parseInfo(_loc5_);
               if(_loc6_.isLeader)
               {
                  _loc2_._leaderNickName = _loc6_.nickName;
               }
               ++_loc2_._memberCount;
               _loc2_._memberList.push(_loc6_);
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function get groupId() : int
      {
         return this._groupId;
      }
      
      public function get fbId() : int
      {
         return this._fbId;
      }
      
      public function get leaderNickName() : String
      {
         return this._leaderNickName;
      }
      
      public function get memberList() : Array
      {
         return this._memberList;
      }
      
      public function get memberCount() : int
      {
         return this._memberCount;
      }
      
      public function get isAutoChallege() : Boolean
      {
         return this._isAutoChallenge;
      }
      
      public function setIsAutoChallenge(param1:Boolean) : void
      {
         this._isAutoChallenge = param1;
      }
   }
}

