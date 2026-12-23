// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familymultifb
{
   public class FamilyMultiFbGroupInfo
   {
      
      private var _groupId:int = -1;
      
      private var _fbId:int = -1;
      
      private var _leaderNickName:String = "undefined";
      
      private var _memberCount:int = -1;
      
      private var _createTime:int = -1;
      
      public function FamilyMultiFbGroupInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : FamilyMultiFbGroupInfo
      {
         var _loc2_:FamilyMultiFbGroupInfo = new FamilyMultiFbGroupInfo();
         if(param1.i != undefined)
         {
            _loc2_._groupId = int(param1.i);
         }
         if(param1.f != undefined)
         {
            _loc2_._fbId = int(param1.f);
         }
         if(param1.n != undefined)
         {
            _loc2_._leaderNickName = String(param1.n);
         }
         if(param1.m != undefined)
         {
            _loc2_._memberCount = int(param1.m);
         }
         if(param1.t != undefined)
         {
            _loc2_._createTime = int(param1.t);
         }
         return _loc2_;
      }
      
      public static function overwrite(param1:FamilyMultiFbGroupInfo, param2:FamilyMultiFbGroupInfo) : void
      {
         if(param1._fbId != -1)
         {
            param2._fbId = param1._fbId;
         }
         if(param1._groupId != -1)
         {
            param2._groupId = param1._groupId;
         }
         if(param1._leaderNickName != "undefined")
         {
            param2._leaderNickName = param1._leaderNickName;
         }
         if(param1._memberCount != -1)
         {
            param2._memberCount = param1._memberCount;
         }
         if(param1._createTime != -1)
         {
            param2._createTime = param1._createTime;
         }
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
      
      public function get memeberCount() : int
      {
         return this._memberCount;
      }
      
      public function get createTime() : int
      {
         return this._createTime;
      }
   }
}

