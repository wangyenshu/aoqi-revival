// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddy
{
   import mmo.interfaces.rentpet.LoanPetInfo;
   import mmo.region.Translator;
   
   public class Buddy
   {
      
      public static const MAX_LEVEL:int = 9;
      
      public static const CLOSE_VALUE_LIMIT:Array = [0,100,300,1000,3000,6000,12000,25000,50000,100000];
      
      public static const CLOSE_LEVEL_DES:Array = Translator.translateArray(["萍水相逢","君子之交","意气相投","亲密无间","心有灵犀","惺惺相惜","情同手足","形影不离","莫逆之交","千里神交"]);
      
      public static const TYPE_CONVERT:Object = {
         "0":BuddyType.CLOSE_FRIEND,
         "1":BuddyType.GENERAL,
         "2":BuddyType.GENERAL,
         "3":BuddyType.GENERAL,
         "4bf":BuddyType.LOVERS_BOY,
         "4gf":BuddyType.LOVERS_GIRL,
         "5gay":BuddyType.BEST_BROTHER,
         "6brother":BuddyType.BROTHER
      };
      
      public var master:int;
      
      private var _nickName:String;
      
      private var _userName:String;
      
      private var _vipType:int;
      
      private var _currentZone:String;
      
      private var _group:int;
      
      private var _nickNameCard:String;
      
      private var _lastLoginTime:Number;
      
      private var _activeDays:int;
      
      private var _sign:String = "";
      
      private var _qqIconUrl:String = "";
      
      private var _clothes:String;
      
      private var _isCloseFriend:Boolean;
      
      private var _closeValue:int;
      
      private var _closeFriendDays:int;
      
      private var _sayHiTimes:int;
      
      private var _presentCountByTa:int;
      
      private var _hasSayHiToday:Boolean;
      
      private var _setupTime:Number;
      
      private var _loanPetInfo:LoanPetInfo;
      
      private var _weeklyRemainRentPetCount:*;
      
      private var _isNew:Boolean = false;
      
      private var _buddyType:int;
      
      public function Buddy()
      {
         super();
      }
      
      public static function get MAX_CLOSE_VALUE() : int
      {
         return CLOSE_VALUE_LIMIT[CLOSE_VALUE_LIMIT.length - 1];
      }
      
      public static function parseInfo(param1:Object) : Buddy
      {
         var _loc2_:Buddy = new Buddy();
         var _loc3_:String = "";
         _loc2_._nickName = param1.nn;
         _loc2_._userName = param1.n;
         _loc2_._vipType = param1.v;
         _loc2_._group = param1.g;
         _loc2_._currentZone = param1.cz;
         _loc2_._nickNameCard = param1.nnc;
         _loc2_._lastLoginTime = param1.lg;
         _loc2_._activeDays = param1.ad;
         _loc2_._sign = param1.sign;
         _loc2_._clothes = param1.uwcs;
         if(param1.nbci == null)
         {
            _loc2_._isCloseFriend = false;
         }
         else
         {
            _loc2_._isCloseFriend = true;
            _loc2_._closeValue = param1.nbci.fn;
            _loc2_._closeFriendDays = 0;
            _loc2_._sayHiTimes = param1.nbci.gn;
            _loc2_._presentCountByTa = param1.nbci.bsgc;
            _loc2_._hasSayHiToday = param1.nbci.sh;
            _loc2_._setupTime = param1.nbci.sd;
            if(_loc2_._closeValue > MAX_CLOSE_VALUE)
            {
               _loc2_._closeValue = MAX_CLOSE_VALUE;
            }
            _loc2_._weeklyRemainRentPetCount = param1.nbci.wlhpc;
            if(param1.nbci.poli != null)
            {
               _loc2_._loanPetInfo = LoanPetInfo.parseInfo(param1.nbci.poli);
            }
            if(param1.nbci.sbci != null)
            {
               _loc3_ = param1.nbci.sbci.identity;
            }
         }
         var _loc4_:String = _loc2_.group + _loc3_;
         _loc2_._buddyType = Buddy.TYPE_CONVERT[_loc4_];
         return _loc2_;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function get nickNameCard() : String
      {
         return this._nickNameCard;
      }
      
      public function get userName() : String
      {
         return this._userName;
      }
      
      public function get vipType() : int
      {
         return this._vipType;
      }
      
      public function get isOnline() : Boolean
      {
         return this._currentZone != "";
      }
      
      public function get group() : int
      {
         return this._group;
      }
      
      public function set currentZone(param1:String) : void
      {
         this._currentZone = param1;
      }
      
      public function get currentZone() : String
      {
         return this._currentZone;
      }
      
      public function set group(param1:int) : void
      {
         this._group = param1;
      }
      
      public function get lastLoginTime() : Number
      {
         return this._lastLoginTime;
      }
      
      public function get isCloseFriend() : Boolean
      {
         return this._isCloseFriend;
      }
      
      public function get buddyType() : int
      {
         return this._buddyType;
      }
      
      public function set buddyType(param1:int) : void
      {
         this._buddyType = param1;
      }
      
      public function set isCloseFriend(param1:Boolean) : void
      {
         this._isCloseFriend = param1;
      }
      
      public function get closeLevel() : int
      {
         var _loc1_:int = 1;
         var _loc2_:int = CLOSE_VALUE_LIMIT.length - 1;
         while(_loc2_ >= 0)
         {
            if(this._closeValue >= CLOSE_VALUE_LIMIT[_loc2_])
            {
               _loc1_ = _loc2_ + 1;
               break;
            }
            _loc2_--;
         }
         return _loc1_;
      }
      
      public function get closeLevelDes() : String
      {
         return Translator.translate(CLOSE_LEVEL_DES[this.closeLevel - 1]);
      }
      
      public function get hasSayHiToday() : Boolean
      {
         return this._hasSayHiToday;
      }
      
      public function set hasSayHiToday(param1:Boolean) : void
      {
         this._hasSayHiToday = param1;
      }
      
      public function get sayiTimes() : int
      {
         return this._sayHiTimes;
      }
      
      public function addSayiTimes() : void
      {
         ++this._sayHiTimes;
      }
      
      public function get sendPresentTimes() : int
      {
         return this._presentCountByTa;
      }
      
      public function addPresentCount() : void
      {
         ++this._presentCountByTa;
      }
      
      public function get closeValue() : int
      {
         return this._closeValue;
      }
      
      public function set closeValue(param1:int) : void
      {
         this._closeValue = param1;
      }
      
      public function get nextLevelValue() : int
      {
         if(this.closeLevel == MAX_LEVEL)
         {
            return MAX_CLOSE_VALUE;
         }
         return CLOSE_VALUE_LIMIT[this.closeLevel];
      }
      
      public function get setupTime() : Number
      {
         return this._setupTime;
      }
      
      public function get loanPetInfo() : LoanPetInfo
      {
         return this._loanPetInfo;
      }
      
      public function set loanPetInfo(param1:LoanPetInfo) : void
      {
         this._loanPetInfo = param1;
      }
      
      public function get weeklyRemainRentPetCount() : int
      {
         return this._weeklyRemainRentPetCount;
      }
      
      public function decWeeklyRemainRentPetCount() : void
      {
         --this._weeklyRemainRentPetCount;
      }
      
      public function get isSpecialFriend() : Boolean
      {
         return this._buddyType >= 2;
      }
      
      public function getActiveDays() : int
      {
         return this._activeDays;
      }
      
      public function get sign() : String
      {
         return this._sign;
      }
      
      public function set sign(param1:String) : void
      {
         this._sign = param1;
      }
      
      public function get qqIconUrl() : String
      {
         return this._qqIconUrl;
      }
      
      public function set qqIconUrl(param1:String) : void
      {
         this._qqIconUrl = param1;
      }
      
      public function get clothes() : String
      {
         return this._clothes;
      }
      
      public function get isNew() : Boolean
      {
         return this._isNew;
      }
      
      public function set isNew(param1:Boolean) : void
      {
         this._isNew = param1;
      }
   }
}

