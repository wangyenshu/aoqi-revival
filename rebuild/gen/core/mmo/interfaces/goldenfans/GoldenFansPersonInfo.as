// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldenfans
{
   public class GoldenFansPersonInfo
   {
      
      private var _fansGroup:GoldenFansGroupInfo;
      
      private var _followGroupList:Array;
      
      private var _goldenGroupIdList:Array;
      
      public function GoldenFansPersonInfo()
      {
         super();
      }
      
      public function get hasCreateGroup() : Boolean
      {
         return this._fansGroup != null;
      }
      
      public function get fansGroup() : GoldenFansGroupInfo
      {
         return this._fansGroup;
      }
      
      public function get followGroupList() : Array
      {
         return this._followGroupList;
      }
      
      public function get goldenGroupIdList() : Array
      {
         return this._goldenGroupIdList;
      }
      
      public function isGoldenFansOfGroup(param1:int) : Boolean
      {
         var _loc2_:int = 0;
         for each(_loc2_ in this._goldenGroupIdList)
         {
            if(_loc2_ == param1)
            {
               return true;
            }
         }
         return false;
      }
      
      public function isFollowTheGroup(param1:int) : Boolean
      {
         var _loc2_:GoldenFansGroupInfo = null;
         for each(_loc2_ in this._followGroupList)
         {
            if(_loc2_.groupId == param1)
            {
               return true;
            }
         }
         return false;
      }
      
      public function parseInfo(param1:Object) : void
      {
         var _loc2_:Object = param1["fif"];
         if(_loc2_ != null)
         {
            this._fansGroup = new GoldenFansGroupInfo();
            this._fansGroup.initGroupInfo(_loc2_);
         }
         else
         {
            this._fansGroup = null;
         }
         this.getFollowGroupList(param1);
         this.getGoldenFansList(param1);
      }
      
      private function getFollowGroupList(param1:Object) : void
      {
         var _loc4_:GoldenFansGroupInfo = null;
         this._followGroupList = [];
         var _loc2_:Array = param1["asl"];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = new GoldenFansGroupInfo();
            _loc4_.initGroupInfo(_loc2_[_loc3_]);
            this._followGroupList.push(_loc4_);
            _loc3_++;
         }
      }
      
      private function getGoldenFansList(param1:Object) : void
      {
         this._goldenGroupIdList = [];
         if(param1["mbs"] != null)
         {
            this._goldenGroupIdList = param1["mbs"];
         }
      }
   }
}

