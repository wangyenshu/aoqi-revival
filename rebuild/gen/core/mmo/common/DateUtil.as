// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import com.adobe.utils.StringUtil;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.globalization.DateTimeFormatter;
   import flash.globalization.LocaleID;
   import flash.utils.getTimer;
   
   public class DateUtil
   {
      
      private static var initServerMs:Number;
      
      private static var initTime:Number;
      
      private static var initServerMs_initTime:Number;
      
      private static var date:Date;
      
      private static var dayCountOfMonth:Array = [31,29,31,30,31,30,31,31,30,31,30,31];
      
      private static var todayZeroClock:Number = 0;
      
      private static var gameCloseClock:Number = 2 * 60 * 60 * 1000;
      
      private static const FULL_DAY:Number = 24 * 60 * 60 * 1000;
      
      private static var timezoneOffset:* = -480;
      
      private static var isInited:Boolean = false;
      
      private static var enterFrameListenerReadied:Boolean = false;
      
      private static var enterFrameCounter:uint = 0;
      
      private static var enterFrameCounter4GetTimerO:uint = 0;
      
      private static var valueOfGetTimer:int = 0;
      
      public function DateUtil()
      {
         super();
      }
      
      public static function init(param1:Number, param2:Stage = null) : *
      {
         var timeMs:Number = param1;
         var stage:Stage = param2;
         initServerMs = timeMs;
         initTime = getTimerO();
         initServerMs_initTime = initServerMs - initTime;
         date = new Date();
         var d:Date = new Date();
         d.setTime(getServerTimeInMS());
         d.setHours((timezoneOffset - d.timezoneOffset) / 60,0,0,0);
         todayZeroClock = d.getTime();
         isInited = true;
         if(stage != null && !enterFrameListenerReadied)
         {
            stage.addEventListener(Event.ENTER_FRAME,function(param1:Event):*
            {
               if(++enterFrameCounter >= uint.MAX_VALUE)
               {
                  enterFrameCounter = 0;
               }
            });
            enterFrameListenerReadied = true;
            valueOfGetTimer = initTime;
         }
      }
      
      public static function getTimerO() : int
      {
         if(enterFrameListenerReadied)
         {
            if(enterFrameCounter4GetTimerO != enterFrameCounter)
            {
               enterFrameCounter4GetTimerO = enterFrameCounter;
               valueOfGetTimer = getTimer();
            }
            return valueOfGetTimer;
         }
         return getTimer();
      }
      
      public static function getTodayZeroClockInMs() : Number
      {
         return todayZeroClock;
      }
      
      public static function getSuitableTime() : Date
      {
         if(isInited)
         {
            return getServerTime();
         }
         return new Date();
      }
      
      public static function getServerTime() : Date
      {
         return new Date(getServerTimeInMS());
      }
      
      public static function getServerTimeInMS() : Number
      {
         var _loc1_:Number = initServerMs + getTimerO() - initTime;
         date = new Date();
         return _loc1_ + (date.timezoneOffset - timezoneOffset) * 60 * 1000;
      }
      
      public static function getServerTimeInMS_SRC() : Number
      {
         return initServerMs + getTimerO() - initTime;
      }
      
      public static function isToday(param1:int, param2:int, param3:int) : Boolean
      {
         var _loc4_:Date = getServerTime();
         return _loc4_.getFullYear() == param1 && _loc4_.getMonth() == param2 && _loc4_.getDate() == param3;
      }
      
      public static function isYesterday(param1:int, param2:int, param3:int) : Boolean
      {
         var _loc4_:Date = getServerTime();
         _loc4_.date -= 1;
         var _loc5_:String = param1 + "-" + (param2 + 1) + "-" + param3;
         return formatDateYMD(_loc4_) == _loc5_;
      }
      
      public static function isAfterToday(param1:int, param2:int, param3:int) : Boolean
      {
         var _loc4_:Date = new Date(param1,param2,param3);
         _loc4_.setHours((timezoneOffset - _loc4_.timezoneOffset) / 60,0,0,0);
         if(_loc4_.getTime() > initServerMs && !isToday(param1,param2,param3))
         {
            return true;
         }
         return false;
      }
      
      public static function isBeforeToday(param1:int, param2:int, param3:int) : Boolean
      {
         return !isToday(param1,param2,param3) && !isAfterToday(param1,param2,param3);
      }
      
      public static function formatDateYMD(param1:Date = null) : String
      {
         var _loc2_:Date = param1 != null ? param1 : getServerTime();
         return _loc2_.getFullYear() + "-" + (_loc2_.getMonth() + 1) + "-" + _loc2_.getDate();
      }
      
      public static function formatDateYMDhms(param1:Date = null) : String
      {
         var _loc2_:Date = param1 != null ? param1 : DateUtil.getServerTime();
         var _loc3_:String = _loc2_.hours < 10 ? "0" + _loc2_.hours.toString() : _loc2_.hours.toString();
         var _loc4_:String = _loc2_.minutes < 10 ? "0" + _loc2_.minutes.toString() : _loc2_.minutes.toString();
         var _loc5_:String = _loc2_.seconds < 10 ? "0" + _loc2_.seconds.toString() : _loc2_.seconds.toString();
         return DateUtil.formatDateYMD(_loc2_) + " " + _loc3_ + ":" + _loc4_ + ":" + _loc5_;
      }
      
      public static function getAstro(param1:int, param2:int) : String
      {
         var _loc3_:String = "摩羯水瓶双鱼牧羊金牛双子巨蟹狮子处女天秤天蝎射手摩羯";
         var _loc4_:Array = new Array(20,19,21,21,21,22,23,23,23,23,22,22);
         return _loc3_.substr(param1 * 2 - (param2 < _loc4_[param1 - 1] ? 2 : 0),2);
      }
      
      public static function validateYMD(param1:String, param2:String, param3:String) : Boolean
      {
         var intYear:* = undefined;
         var intMonth:* = undefined;
         var intDay:* = undefined;
         var date:Date = null;
         var year:String = param1;
         var month:String = param2;
         var day:String = param3;
         try
         {
            if(year == null || month == null || day == null || year.length == 0 || month.length == 0 || day.length == 0)
            {
               return false;
            }
            intYear = parseInt(year);
            intMonth = parseInt(month);
            intDay = parseInt(day);
            date = new Date();
            if(intYear < 1900 || intYear > date.getFullYear() || intMonth < 1 || intMonth > 12 || intDay < 1 || intDay > 31)
            {
               return false;
            }
            if(intMonth != 2)
            {
               return intDay <= dayCountOfMonth[intMonth - 1];
            }
            if(intYear % 4 != 0)
            {
               return intDay <= 28;
            }
            if(intYear % 100 != 0)
            {
               return intDay <= 29;
            }
            if(intYear % 400 == 0)
            {
               return intDay <= 29;
            }
            if(intYear % 400 != 0)
            {
               return intDay <= 28;
            }
            if(intDay > 29)
            {
               return false;
            }
         }
         catch(err:Error)
         {
            return false;
         }
         return true;
      }
      
      public static function std(param1:String, param2:Boolean = true, param3:Boolean = false) : Date
      {
         var _loc4_:Array = [param1];
         if(param2)
         {
            _loc4_.push(getServerClosedTimeStr());
         }
         if(param3)
         {
            _loc4_.push(" GMT+8");
         }
         return new Date(_loc4_.join(""));
      }
      
      public static function parse(param1:String, param2:Boolean = false) : Date
      {
         if(param1 == null || param1 == "")
         {
            return null;
         }
         return DateUtil.parseDate(param1,param2);
      }
      
      public static function parse_GMT8(param1:String, param2:Boolean = false) : Date
      {
         if(param1 == null || param1 == "")
         {
            return null;
         }
         return DateUtil.parseDate_GMT8(param1,param2);
      }
      
      public static function parseDate(param1:String, param2:Boolean = false) : Date
      {
         return parseDateR(param1,param2,false);
      }
      
      public static function parseDate_GMT8(param1:String, param2:Boolean = false) : Date
      {
         return parseDateR(param1,param2,true);
      }
      
      private static function parseDateR(param1:String, param2:Boolean, param3:Boolean) : Date
      {
         var _loc9_:Date = null;
         var _loc11_:Array = null;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         if(param1 == null || param1 == "")
         {
            throw new ArgumentError();
         }
         if(param1.indexOf("/") > 0)
         {
            param1 = StringUtil.replaceAll(param1,"/","-");
         }
         if(param1.indexOf("-") >= 0)
         {
            param1 = checkGetFormationString(param1);
         }
         if(param2)
         {
            param1 += getServerClosedTimeStr();
         }
         var _loc4_:Array = param1.split(" ");
         var _loc5_:String = _loc4_[0];
         var _loc6_:int = int(_loc5_.substr(0,4));
         var _loc7_:int = int(_loc5_.substr(4,2));
         var _loc8_:int = int(_loc5_.substr(6,2));
         if(_loc4_.length > 1)
         {
            _loc5_ = _loc4_[1];
            _loc11_ = _loc5_.split(":");
            _loc12_ = int(_loc11_[0]);
            _loc13_ = int(_loc11_[1]);
            _loc14_ = int(_loc11_[2]);
            _loc9_ = new Date(_loc6_,_loc7_ - 1,_loc8_,_loc12_,_loc13_,_loc14_);
         }
         else
         {
            _loc9_ = new Date(_loc6_,_loc7_ - 1,_loc8_);
         }
         if(!param3)
         {
            return _loc9_;
         }
         var _loc10_:Number = _loc9_.getTime();
         _loc10_ = _loc10_ - _loc9_.timezoneOffset * 60 * 1000 + timezoneOffset * 60 * 1000;
         return new Date(_loc10_);
      }
      
      private static function checkGetFormationString(param1:String) : String
      {
         var _loc2_:Array = param1.split(" ");
         var _loc3_:String = _loc2_[0];
         var _loc4_:Array = _loc3_.split("-");
         var _loc5_:int = int(_loc4_[0]);
         var _loc6_:String = getNumberString(int(_loc4_[1]));
         var _loc7_:String = getNumberString(int(_loc4_[2]));
         var _loc8_:String = _loc5_ + "" + _loc6_ + _loc7_;
         if(_loc2_.length > 1)
         {
            _loc8_ += " ";
            _loc8_ += _loc2_[1];
         }
         return _loc8_;
      }
      
      private static function getNumberString(param1:int) : String
      {
         if(param1 > 9)
         {
            return param1 + "";
         }
         return "0" + param1;
      }
      
      public static function getGameCloseClockTime() : Number
      {
         return gameCloseClock;
      }
      
      public static function getPassedDays(param1:String) : int
      {
         var _loc2_:Number = parseDate_GMT8(param1,false).getTime();
         var _loc3_:Number = getTodayZeroClockInMs() + (isRegardAsYesterday() ? -FULL_DAY : 0);
         return int(Math.floor((_loc3_ - _loc2_) / FULL_DAY));
      }
      
      public static function isRegardAsYesterday() : Boolean
      {
         var _loc1_:Number = (getServerTimeInMS_SRC() - getTodayZeroClockInMs()) % FULL_DAY;
         return getGameCloseClockTime() > _loc1_;
      }
      
      public static function isAfterTimeWithDelayClose(param1:String) : Boolean
      {
         var _loc2_:Array = null;
         var _loc3_:String = null;
         param1 = StringUtil.trim(param1);
         if(param1.indexOf(" ") != -1 || param1.indexOf(":") == -1)
         {
            _loc2_ = param1.split(" ");
            if(_loc2_.length == 2)
            {
               return getServerTimeInMS() >= parseDate(param1).getTime();
            }
            return getServerTimeInMS() >= parseDate(param1 + " 02:00:00").getTime();
         }
         _loc3_ = formatDateYMD() + " " + param1;
         return isRegardAsYesterday() || isAfterTimeWithDelayClose(_loc3_);
      }
      
      public static function getServerClosedTimeStr() : String
      {
         return " 02:00:00";
      }
      
      public static function format(param1:Date, param2:String) : String
      {
         var _loc3_:DateTimeFormatter = new DateTimeFormatter(LocaleID.DEFAULT);
         _loc3_.setDateTimePattern(param2);
         return _loc3_.format(param1);
      }
      
      public static function compileMe() : void
      {
      }
   }
}

