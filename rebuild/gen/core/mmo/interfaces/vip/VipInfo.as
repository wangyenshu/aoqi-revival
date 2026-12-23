// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.vip
{
   public class VipInfo
   {
      
      private var _vipType:int;
      
      private var _vipLevel:int;
      
      private var _vipScore:int;
      
      private var _endDate:Date;
      
      private var _leftDay:int;
      
      private var _vipDetail:int;
      
      private var _userName:String;
      
      public function VipInfo()
      {
         super();
      }
      
      public static function parseServerResponse(param1:Object) : VipInfo
      {
         var _loc3_:Array = null;
         var _loc4_:Date = null;
         var _loc5_:Number = NaN;
         var _loc2_:VipInfo = new VipInfo();
         _loc2_._vipLevel = int(param1.l);
         _loc2_._vipScore = int(param1.s);
         _loc2_._vipType = int(param1.t);
         _loc2_._userName = String(param1.n);
         _loc2_._vipDetail = int(param1.d);
         if(param1.e == "")
         {
            _loc2_._endDate = null;
         }
         else
         {
            _loc3_ = String(param1.e).split("-");
            _loc2_._endDate = new Date(_loc3_[0],_loc3_[1] - 1,_loc3_[2]);
            _loc4_ = new Date();
            _loc5_ = _loc2_._endDate.time - _loc4_.time;
            if(_loc5_ < 0)
            {
               if(_loc2_._endDate.fullYear == _loc4_.fullYear && _loc2_._endDate.month == _loc4_.month && _loc2_._endDate.date == _loc4_.date)
               {
                  _loc2_._leftDay = 1;
               }
               else
               {
                  _loc2_._leftDay = -1;
               }
            }
            else
            {
               _loc2_._leftDay = Math.floor(_loc5_ / (1000 * 60 * 60 * 24)) + 2;
            }
         }
         return _loc2_;
      }
      
      public function get vipType() : int
      {
         return this._vipType;
      }
      
      public function get vipLevel() : int
      {
         return this._vipLevel;
      }
      
      public function get vipScore() : int
      {
         return this._vipScore;
      }
      
      public function get endDate() : Date
      {
         return this._endDate;
      }
      
      public function get leftDay() : int
      {
         return this._leftDay;
      }
      
      public function get vipDetail() : int
      {
         return this._vipDetail;
      }
      
      public function get userName() : String
      {
         return this._userName;
      }
   }
}

