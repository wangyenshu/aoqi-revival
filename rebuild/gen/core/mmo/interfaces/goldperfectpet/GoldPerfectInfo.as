// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldperfectpet
{
   public class GoldPerfectInfo
   {
      
      private var _name:String;
      
      private var _raceIdArray:Array;
      
      private var _perfectPrizeInfo:GoldPerfectPrizeInfo;
      
      private var _perfectOtherInfo:GoldPerfectOtherInfo;
      
      private var _showRaceId:int;
      
      private var _groupId:int;
      
      private var _showType:int;
      
      private var _strBitmap:String;
      
      private var _strDiscount:String;
      
      public function GoldPerfectInfo(param1:int, param2:String, param3:Array, param4:String, param5:String, param6:int, param7:int, param8:GoldPerfectOtherInfo, param9:GoldPerfectPrizeInfo)
      {
         super();
         this._strBitmap = param4;
         this._strDiscount = param5;
         this._showRaceId = param1;
         this._name = param2;
         this._raceIdArray = param3;
         this._groupId = param6;
         this._showType = param7;
         this._perfectPrizeInfo = param9;
         this._perfectOtherInfo = param8;
      }
      
      public function get raceIdArray() : Array
      {
         return this._raceIdArray;
      }
      
      public function get perfectPrizeInfo() : GoldPerfectPrizeInfo
      {
         return this._perfectPrizeInfo;
      }
      
      public function get perfectOtherInfo() : GoldPerfectOtherInfo
      {
         return this._perfectOtherInfo;
      }
      
      public function get showRaceId() : int
      {
         return this._showRaceId;
      }
      
      public function get groupId() : int
      {
         return this._groupId;
      }
      
      public function get isBitmapIcon() : Boolean
      {
         return this._strBitmap.indexOf("1") != -1;
      }
      
      public function get isDiscount() : Boolean
      {
         return this._strDiscount.indexOf("1") != -1;
      }
      
      public function get discountID() : int
      {
         return this._strDiscount == "" ? -1 : int(this._strDiscount);
      }
      
      public function copy() : GoldPerfectInfo
      {
         var _loc1_:GoldPerfectPrizeInfo = this._perfectPrizeInfo.copy();
         var _loc2_:GoldPerfectOtherInfo = this._perfectOtherInfo.copy();
         var _loc3_:Array = this._raceIdArray.concat();
         return new GoldPerfectInfo(this._showRaceId,this._name,this._raceIdArray,this._strBitmap,this._strDiscount,this._groupId,this._showType,_loc2_,_loc1_);
      }
      
      public function get isOnlyShowInTest() : Boolean
      {
         return this._showType == 1;
      }
   }
}

