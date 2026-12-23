// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldenfans
{
   public class GoldenFansGroupInfo
   {
      
      private var _groupId:int;
      
      private var _groupName:String;
      
      private var _nickName:String;
      
      private var _userName:String;
      
      private var _clothes:String;
      
      private var _nickNameCard:String;
      
      private var _worldRange:int;
      
      private var _activeValue:int;
      
      private var _todayDiamonds:int;
      
      private var _state:int;
      
      private var _goldenFanMaxNum:int;
      
      private var _yesterFansNum:int;
      
      private var _totalFansNum:int;
      
      private var _goldenFansNum:int;
      
      private var _castEventStr:String;
      
      private var _todayCharmValue:int;
      
      private var _yesterdayCharmValue:int;
      
      private var _params:Object;
      
      private var _logoInfo:String;
      
      public function GoldenFansGroupInfo()
      {
         super();
      }
      
      public function initGroupInfo(param1:Object) : void
      {
         this._params = param1;
         this._groupId = param1["u"];
         this._groupName = param1["fn"];
         this._userName = param1["ddi"];
         this._nickName = param1["nn"];
         this._nickNameCard = param1["nnc"];
         this._totalFansNum = param1["an"];
         this._yesterFansNum = param1["lan"];
         this._goldenFanMaxNum = param1["mmn"];
         this._goldenFansNum = param1["mn"];
         this._worldRange = param1["r"];
         this._activeValue = param1["ad"];
         this._todayDiamonds = param1["dn"];
         this._state = param1["s"];
         this._clothes = param1["c"];
         this._castEventStr = param1["d"] != null ? param1["d"] : "";
         this._todayCharmValue = param1["tcv"];
         this._yesterdayCharmValue = param1["lcv"];
         this._logoInfo = param1["lg"];
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      public function get groupId() : int
      {
         return this._groupId;
      }
      
      public function get clothes() : String
      {
         return this._clothes;
      }
      
      public function get groupOwnerName() : String
      {
         return this._nickName;
      }
      
      public function get groupOwnerDuoDuoId() : String
      {
         return this._userName;
      }
      
      public function get groupName() : String
      {
         return this._groupName;
      }
      
      public function get goldenFanMaxNum() : int
      {
         return this._goldenFanMaxNum;
      }
      
      public function get fansNum() : int
      {
         return this._totalFansNum;
      }
      
      public function get goldenFansNum() : int
      {
         return this._goldenFansNum;
      }
      
      public function get worldRange() : int
      {
         return this._worldRange;
      }
      
      public function get yesterFansNum() : int
      {
         return this._yesterFansNum;
      }
      
      public function get todayDiamonds() : int
      {
         return this._todayDiamonds;
      }
      
      public function get state() : int
      {
         return this._state;
      }
      
      public function get castEventStr() : String
      {
         return this._castEventStr;
      }
      
      public function get yesterdayCharm() : int
      {
         return this._yesterdayCharmValue;
      }
      
      public function get logoInfo() : String
      {
         return this._logoInfo;
      }
      
      public function get activeValue() : int
      {
         return this._activeValue;
      }
   }
}

