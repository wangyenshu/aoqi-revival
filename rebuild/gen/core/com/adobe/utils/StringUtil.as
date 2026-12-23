// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.adobe.utils
{
   public class StringUtil
   {
      
      private static const OPERATORS:Array = ["*","/","+","-"];
      
      private static const BRACKETS:Array = ["(",")"];
      
      public function StringUtil()
      {
         super();
      }
      
      public static function stringsAreEqual(param1:String, param2:String, param3:Boolean) : Boolean
      {
         if(param3)
         {
            return param1 == param2;
         }
         return param1.toUpperCase() == param2.toUpperCase();
      }
      
      public static function trim(param1:String) : String
      {
         return StringUtil.ltrim(StringUtil.rtrim(param1));
      }
      
      public static function ltrim(param1:String) : String
      {
         var _loc2_:Number = param1.length;
         var _loc3_:Number = 0;
         while(_loc3_ < _loc2_)
         {
            if(param1.charCodeAt(_loc3_) > 32)
            {
               return param1.substring(_loc3_);
            }
            _loc3_++;
         }
         return "";
      }
      
      public static function rtrim(param1:String) : String
      {
         var _loc2_:Number = param1.length;
         var _loc3_:Number = _loc2_;
         while(_loc3_ > 0)
         {
            if(param1.charCodeAt(_loc3_ - 1) > 32)
            {
               return param1.substring(0,_loc3_);
            }
            _loc3_--;
         }
         return "";
      }
      
      public static function beginsWith(param1:String, param2:String) : Boolean
      {
         return param2 == param1.substring(0,param2.length);
      }
      
      public static function endsWith(param1:String, param2:String) : Boolean
      {
         return param2 == param1.substring(param1.length - param2.length);
      }
      
      public static function remove(param1:String, param2:String) : String
      {
         return StringUtil.replace(param1,param2,"");
      }
      
      public static function replace(param1:String, param2:String, param3:String) : String
      {
         var _loc9_:Number = NaN;
         var _loc4_:String = new String();
         var _loc5_:Boolean = false;
         var _loc6_:Number = param1.length;
         var _loc7_:Number = param2.length;
         var _loc8_:Number = 0;
         for(; _loc8_ < _loc6_; _loc8_++)
         {
            if(param1.charAt(_loc8_) == param2.charAt(0))
            {
               _loc5_ = true;
               _loc9_ = 0;
               while(_loc9_ < _loc7_)
               {
                  if(param1.charAt(_loc8_ + _loc9_) != param2.charAt(_loc9_))
                  {
                     _loc5_ = false;
                     break;
                  }
                  _loc9_++;
               }
               if(_loc5_)
               {
                  _loc4_ += param3;
                  _loc8_ += _loc7_ - 1;
                  continue;
               }
            }
            _loc4_ += param1.charAt(_loc8_);
         }
         return _loc4_;
      }
      
      public static function split2IntegerList(param1:String, param2:String = ",") : Vector.<int>
      {
         var _loc5_:String = null;
         var _loc3_:Vector.<int> = new Vector.<int>();
         if(StringUtil.isNullOrEmpty(param1))
         {
            return _loc3_;
         }
         var _loc4_:Array = param1.split(param2);
         for each(_loc5_ in _loc4_)
         {
            _loc3_.push(parseInt(_loc5_));
         }
         return _loc3_;
      }
      
      public static function split2IntegerArray(param1:String, param2:String = ",") : Array
      {
         var _loc5_:String = null;
         var _loc3_:Array = [];
         if(StringUtil.isNullOrEmpty(param1))
         {
            return _loc3_;
         }
         var _loc4_:Array = param1.split(param2);
         for each(_loc5_ in _loc4_)
         {
            _loc3_.push(parseInt(_loc5_));
         }
         return _loc3_;
      }
      
      public static function replaceAll(param1:String, param2:String, param3:String) : String
      {
         if(StringUtil.isNullOrEmpty(param1))
         {
            return "";
         }
         return param1.split(param2).join(param3);
      }
      
      public static function isNullOrEmpty(param1:String) : Boolean
      {
         return param1 == null || param1.length == 0;
      }
      
      public static function format(param1:String, ... rest) : String
      {
         var _loc3_:* = undefined;
         for each(_loc3_ in rest)
         {
            if(_loc3_ is String)
            {
               param1 = param1.replace("%s",_loc3_);
            }
            else if(_loc3_ is int)
            {
               param1 = param1.replace("%d",_loc3_);
            }
            else if(_loc3_ is Number)
            {
               param1 = param1.replace("%f",_loc3_);
            }
         }
         return param1;
      }
      
      private static function computeStringWithoutBracket(param1:String) : Number
      {
         var _loc6_:* = undefined;
         var _loc12_:* = undefined;
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         if(param1.charAt(0) != "-")
         {
            param1 = "+" + param1;
         }
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc12_ = param1.charAt(_loc5_);
            if(OPERATORS.indexOf(_loc12_) != -1)
            {
               _loc4_.push(_loc5_);
               _loc3_.push(_loc12_);
            }
            _loc5_++;
         }
         var _loc7_:int = 1;
         while(_loc7_ < _loc4_.length)
         {
            _loc6_ = param1.substring(_loc4_[_loc7_ - 1] + 1,_loc4_[_loc7_]);
            _loc2_.push(_loc6_);
            _loc7_++;
         }
         _loc6_ = param1.substring(_loc4_[_loc4_.length - 1] + 1);
         _loc2_.push(_loc6_);
         if(_loc3_[0] == "-")
         {
            _loc2_[0] = -_loc2_[0];
         }
         _loc3_.shift();
         var _loc8_:int = _loc3_.indexOf("*");
         var _loc9_:int = _loc3_.indexOf("/");
         while(_loc8_ != -1 || _loc9_ != -1)
         {
            if(_loc8_ != -1 && _loc9_ != -1)
            {
               if(_loc8_ < _loc9_)
               {
                  doCalculate(_loc2_,_loc3_,_loc8_);
                  _loc9_ = _loc3_.indexOf("/");
                  doCalculate(_loc2_,_loc3_,_loc9_);
               }
               else
               {
                  doCalculate(_loc2_,_loc3_,_loc9_);
                  _loc8_ = _loc3_.indexOf("*");
                  doCalculate(_loc2_,_loc3_,_loc8_);
               }
            }
            else if(_loc8_ != -1)
            {
               doCalculate(_loc2_,_loc3_,_loc8_);
            }
            else
            {
               doCalculate(_loc2_,_loc3_,_loc9_);
            }
            _loc8_ = _loc3_.indexOf("*");
            _loc9_ = _loc3_.indexOf("/");
         }
         var _loc10_:int = _loc3_.indexOf("+");
         var _loc11_:int = _loc3_.indexOf("-");
         while(_loc10_ != -1 || _loc11_ != -1)
         {
            if(_loc10_ != -1 && _loc11_ != -1)
            {
               if(_loc10_ < _loc11_)
               {
                  doCalculate(_loc2_,_loc3_,_loc10_);
                  _loc11_ = _loc3_.indexOf("-");
                  doCalculate(_loc2_,_loc3_,_loc11_);
               }
               else
               {
                  doCalculate(_loc2_,_loc3_,_loc11_);
                  _loc10_ = _loc3_.indexOf("+");
                  doCalculate(_loc2_,_loc3_,_loc10_);
               }
            }
            else if(_loc10_ != -1)
            {
               doCalculate(_loc2_,_loc3_,_loc10_);
            }
            else
            {
               doCalculate(_loc2_,_loc3_,_loc11_);
            }
            _loc10_ = _loc3_.indexOf("+");
            _loc11_ = _loc3_.indexOf("-");
         }
         return _loc2_[0];
      }
      
      private static function doCalculate(param1:Array, param2:Array, param3:int) : void
      {
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         _loc4_ = Number(param1.splice(param3,1)[0]);
         _loc5_ = Number(param1.splice(param3,1)[0]);
         var _loc7_:String = param2.splice(param3,1)[0];
         switch(_loc7_)
         {
            case "*":
               _loc6_ = _loc4_ * _loc5_;
               break;
            case "/":
               _loc6_ = _loc4_ / _loc5_;
               break;
            case "+":
               _loc6_ = _loc4_ + _loc5_;
               break;
            case "-":
               _loc6_ = _loc4_ - _loc5_;
         }
         param1.splice(param3,0,_loc6_);
      }
      
      private static function getNextBraketsIndex(param1:String) : Array
      {
         var _loc5_:* = undefined;
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc5_ = param1.charAt(_loc4_);
            if(_loc5_ == "(")
            {
               _loc3_.push(_loc4_);
            }
            else if(_loc5_ == ")")
            {
               _loc2_.push([_loc3_.pop(),_loc4_]);
               break;
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function computeString(param1:String) : Number
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Array = null;
         var _loc7_:String = null;
         var _loc8_:* = undefined;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc2_:RegExp = new RegExp("[\\(\\)\\d\\+\\-\\*/\\.]*");
         if(param1.match(_loc2_).length <= 0)
         {
            return 0;
         }
         var _loc3_:Array = [];
         _loc3_ = getNextBraketsIndex(param1);
         while(_loc3_.length > 0)
         {
            _loc6_ = _loc3_.shift();
            _loc4_ = int(_loc6_[0]);
            _loc5_ = int(_loc6_[1]);
            _loc7_ = param1.substring(_loc4_ + 1,_loc5_);
            _loc8_ = computeStringWithoutBracket(_loc7_);
            _loc9_ = param1.substring(0,_loc4_);
            _loc10_ = param1.substring(_loc5_ + 1);
            param1 = _loc9_ + _loc8_ + _loc10_;
            _loc3_ = getNextBraketsIndex(param1);
         }
         return computeStringWithoutBracket(param1);
      }
      
      public static function formatNumber(param1:int, param2:int) : String
      {
         var _loc3_:String = param1 + "";
         while(_loc3_.length < param2)
         {
            _loc3_ = "0" + param1;
         }
         return _loc3_;
      }
   }
}

