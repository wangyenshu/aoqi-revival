// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.badwordsfilter
{
   import flash.utils.ByteArray;
   
   public class WordHelper
   {
      
      private static var DEFAULT_IGNORE_CHARS:String = "勹灬冫屮辶刂匚阝廾丨虍彐卩钅冂冖宀疒肀丿攵凵犭亻彡饣礻扌氵纟亠囗忄讠衤廴尢夂丶";
      
      private static var CN_2_DIGIT_NUMBER:Object = {
         "零":"0",
         "一":"1",
         "二":"2",
         "三":"3",
         "四":"4",
         "五":"5",
         "六":"6",
         "七":"7",
         "八":"8",
         "九":"9"
      };
      
      public function WordHelper()
      {
         super();
      }
      
      public static function isIgnoreChar(param1:String, param2:Boolean) : Boolean
      {
         if(DEFAULT_IGNORE_CHARS.indexOf(param1) != -1)
         {
            return true;
         }
         if(param1 >= "A" && param1 <= "Z" || param1 >= "a" && param1 <= "z" || param1 >= "0" && param1 <= "9")
         {
            return param2;
         }
         if(isChinese(param1))
         {
            return false;
         }
         return false;
      }
      
      public static function isPureChineseString(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            if(isChinese(param1.charAt(_loc2_)) == false)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      public static function isChinese(param1:String) : Boolean
      {
         var _loc2_:Array = param1.match(/[一-龥]/g);
         return _loc2_ != null && _loc2_.length != 0;
      }
      
      public static function convertToSimplifiedChinese(param1:String) : String
      {
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc2_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1.charAt(_loc3_);
            _loc5_ = ChineseDict.FT_2_JT_MAP[_loc4_];
            _loc2_ = _loc2_.concat(_loc5_ == null ? _loc4_ : _loc5_);
            _loc3_++;
         }
         return _loc2_;
      }
      
      public static function isBlankString(param1:String) : Boolean
      {
         if(param1 == null)
         {
            return true;
         }
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            if(param1.charAt(_loc2_) != " ")
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      public static function trimString(param1:String) : String
      {
         if(param1 == null)
         {
            return null;
         }
         var _loc2_:int = param1.length;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_ && param1.charAt(_loc3_) == " ")
         {
            _loc3_++;
         }
         while(_loc3_ < _loc2_ && param1.charAt(_loc2_ - 1) == " ")
         {
            _loc2_--;
         }
         return _loc3_ > 0 || _loc2_ < param1.length ? param1.substring(_loc3_,_loc2_) : param1;
      }
      
      private static function quanJiao2banJiao(param1:String) : String
      {
         var _loc2_:int = param1.charCodeAt();
         if(_loc2_ == 12288)
         {
            return String.fromCharCode(32);
         }
         if(_loc2_ > 65280 && _loc2_ < 65375)
         {
            return String.fromCharCode(_loc2_ - 65248);
         }
         return param1;
      }
      
      public static function transferToNormalSimpleChar(param1:String) : String
      {
         var _loc2_:String = null;
         param1 = quanJiao2banJiao(param1);
         if(isChinese(param1))
         {
            _loc2_ = convertToSimplifiedChinese(param1);
            if(_loc2_ != null)
            {
               param1 = _loc2_;
            }
         }
         else
         {
            param1 = param1.toLowerCase();
         }
         return param1;
      }
      
      public static function transferToNormalChar(param1:String, param2:Boolean) : String
      {
         var _loc3_:NormalCharTranferResult = transferToNormalCharAndRecordIgnoreCharIndex(param1,param2);
         return _loc3_ == null ? null : _loc3_.filteredText;
      }
      
      public static function transferToNormalCharAndRecordIgnoreCharIndex(param1:String, param2:Boolean) : NormalCharTranferResult
      {
         var _loc6_:String = null;
         if(isBlankString(param1))
         {
            return null;
         }
         var _loc3_:String = "";
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc6_ = param1.charAt(_loc5_);
            _loc6_ = transferToNormalSimpleChar(_loc6_);
            if(isIgnoreChar(_loc6_,param2))
            {
               _loc4_.push(_loc5_);
            }
            else
            {
               _loc3_ = _loc3_.concat(_loc6_);
            }
            _loc5_++;
         }
         return new NormalCharTranferResult(_loc3_,_loc4_);
      }
      
      public static function insertChar(param1:String, param2:int, param3:String) : String
      {
         return param1.substring(0,param2) + param3 + param1.substring(param2);
      }
      
      public static function setCharAt(param1:String, param2:int, param3:String) : String
      {
         return param1.substring(0,param2) + param3 + param1.substring(param2 + 1);
      }
      
      public static function readTxtToList(param1:Class) : Array
      {
         var _loc2_:ByteArray = new param1();
         var _loc3_:String = _loc2_.readUTFBytes(_loc2_.bytesAvailable);
         return _loc3_.split(/\n|\r\n/);
      }
      
      public static function listToMap(param1:Array) : Object
      {
         var _loc3_:String = null;
         var _loc2_:Object = new Object();
         for each(_loc3_ in param1)
         {
            _loc2_[_loc3_] = 1;
         }
         return _loc2_;
      }
   }
}

