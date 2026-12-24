// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.utils
{
   import com.fairygui.GObject;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Stage;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class ToolSet
   {
      
      public static var GRAY_FILTERS:Array = [new ColorMatrixFilter([0.299,0.587,0.114,0,0,0.299,0.587,0.114,0,0,0.299,0.587,0.114,0,0,0,0,0,1,0])];
      
      public static var BRIGHT_FILTERS:Array = [new ColorMatrixFilter([1,0,0,0,50,0,1,0,0,50,0,0,1,0,50,0,0,0,1,0])];
      
      public static const RAD_TO_DEG:Number = 180 / Math.PI;
      
      public static const DEG_TO_RAD:Number = Math.PI / 180;
      
      private static var tileIndice:Array = [-1,0,-1,2,4,3,-1,1,-1];
      
      public function ToolSet()
      {
         super();
      }
      
      public static function startsWith(param1:String, param2:String, param3:Boolean = false) : Boolean
      {
         if(!param1)
         {
            return false;
         }
         if(param1.length < param2.length)
         {
            return false;
         }
         param1 = param1.substring(0,param2.length);
         if(!param3)
         {
            return param1 == param2;
         }
         return param1.toLowerCase() == param2.toLowerCase();
      }
      
      public static function endsWith(param1:String, param2:String, param3:Boolean = false) : Boolean
      {
         if(!param1)
         {
            return false;
         }
         if(param1.length < param2.length)
         {
            return false;
         }
         param1 = param1.substring(param1.length - param2.length);
         if(!param3)
         {
            return param1 == param2;
         }
         return param1.toLowerCase() == param2.toLowerCase();
      }
      
      public static function trim(param1:String) : String
      {
         return trimLeft(trimRight(param1));
      }
      
      public static function trimLeft(param1:String) : String
      {
         var _loc2_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc2_ = param1.charAt(_loc3_);
            if(_loc2_ != " " && _loc2_ != "\n" && _loc2_ != "\r")
            {
               break;
            }
            _loc3_++;
         }
         return param1.substr(_loc3_);
      }
      
      public static function trimRight(param1:String) : String
      {
         var _loc2_:String = "";
         var _loc3_:int = param1.length - 1;
         while(_loc3_ >= 0)
         {
            _loc2_ = param1.charAt(_loc3_);
            if(_loc2_ != " " && _loc2_ != "\n" && _loc2_ != "\r")
            {
               break;
            }
            _loc3_--;
         }
         return param1.substring(0,_loc3_ + 1);
      }
      
      public static function convertToHtmlColor(param1:uint, param2:Boolean = false) : String
      {
         var _loc3_:String = null;
         if(param2)
         {
            _loc3_ = (param1 >> 24 & 0xFF).toString(16);
         }
         else
         {
            _loc3_ = "";
         }
         var _loc4_:String = (param1 >> 16 & 0xFF).toString(16);
         var _loc5_:String = (param1 >> 8 & 0xFF).toString(16);
         var _loc6_:String = (param1 & 0xFF).toString(16);
         if(_loc3_.length == 1)
         {
            _loc3_ = "0" + _loc3_;
         }
         if(_loc4_.length == 1)
         {
            _loc4_ = "0" + _loc4_;
         }
         if(_loc5_.length == 1)
         {
            _loc5_ = "0" + _loc5_;
         }
         if(_loc6_.length == 1)
         {
            _loc6_ = "0" + _loc6_;
         }
         return "#" + _loc3_ + _loc4_ + _loc5_ + _loc6_;
      }
      
      public static function convertFromHtmlColor(param1:String, param2:Boolean = false) : uint
      {
         if(param1.length < 1)
         {
            return 0;
         }
         if(param1.charAt(0) == "#")
         {
            param1 = param1.substr(1);
         }
         if(param1.length == 8)
         {
            return (parseInt(param1.substr(0,2),16) << 24) + parseInt(param1.substr(2),16);
         }
         if(param2)
         {
            return 4278190080 + parseInt(param1,16);
         }
         return parseInt(param1,16);
      }
      
      public static function encodeHTML(param1:String) : String
      {
         if(!param1)
         {
            return "";
         }
         return param1.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/'/g,"&apos;");
      }
      
      public static function decodeXML(param1:String) : String
      {
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc2_:int = param1.length;
         var _loc3_:String = "";
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         while(true)
         {
            _loc5_ = param1.indexOf("&",_loc4_);
            if(_loc5_ == -1)
            {
               _loc3_ += param1.substr(_loc4_);
               break;
            }
            _loc3_ += param1.substr(_loc4_,_loc5_ - _loc4_);
            _loc4_ = _loc5_ + 1;
            _loc5_ = _loc4_;
            _loc6_ = Math.min(_loc2_,_loc5_ + 10);
            while(_loc5_ < _loc6_)
            {
               if(param1.charCodeAt(_loc5_) == 59)
               {
                  break;
               }
               _loc5_++;
            }
            if(_loc5_ < _loc6_ && _loc5_ > _loc4_)
            {
               _loc7_ = param1.substr(_loc4_,_loc5_ - _loc4_);
               _loc8_ = 0;
               if(_loc7_.charCodeAt(0) == 35)
               {
                  if(_loc7_.length > 1)
                  {
                     if(_loc7_.charAt(1) == "x")
                     {
                        _loc8_ = parseInt(_loc7_.substr(2),16);
                     }
                     else
                     {
                        _loc8_ = parseInt(_loc7_.substr(1));
                     }
                     _loc3_ += String.fromCharCode(_loc8_);
                     _loc4_ = _loc5_ + 1;
                  }
                  else
                  {
                     _loc3_ += "&";
                  }
               }
               else
               {
                  switch(_loc7_)
                  {
                     case "amp":
                        _loc8_ = 38;
                        break;
                     case "apos":
                        _loc8_ = 39;
                        break;
                     case "gt":
                        _loc8_ = 62;
                        break;
                     case "lt":
                        _loc8_ = 60;
                        break;
                     case "nbsp":
                        _loc8_ = 32;
                        break;
                     case "quot":
                        _loc8_ = 34;
                  }
                  if(_loc8_ > 0)
                  {
                     _loc3_ += String.fromCharCode(_loc8_);
                     _loc4_ = _loc5_ + 1;
                  }
                  else
                  {
                     _loc3_ += "&";
                  }
               }
            }
            else
            {
               _loc3_ += "&";
            }
         }
         return _loc3_;
      }
      
      public static function scaleBitmapWith9Grid(param1:BitmapData, param2:Rectangle, param3:int, param4:int, param5:Boolean = false, param6:int = 0) : BitmapData
      {
         var _loc10_:Array = null;
         var _loc11_:Array = null;
         var _loc12_:Rectangle = null;
         var _loc13_:Rectangle = null;
         var _loc16_:Number = NaN;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:BitmapData = null;
         if(param3 == 0 || param4 == 0)
         {
            return new BitmapData(1,1,param1.transparent,0);
         }
         var _loc7_:BitmapData = new BitmapData(param3,param4,param1.transparent,0);
         var _loc8_:Array = [0,param2.top,param2.bottom,param1.height];
         var _loc9_:Array = [0,param2.left,param2.right,param1.width];
         if(param4 >= param1.height - param2.height)
         {
            _loc10_ = [0,param2.top,param4 - (param1.height - param2.bottom),param4];
         }
         else
         {
            _loc16_ = param2.top / (param1.height - param2.bottom);
            _loc16_ = param4 * _loc16_ / (1 + _loc16_);
            _loc10_ = [0,_loc16_,_loc16_,param4];
         }
         if(param3 >= param1.width - param2.width)
         {
            _loc11_ = [0,param2.left,param3 - (param1.width - param2.right),param3];
         }
         else
         {
            _loc16_ = param2.left / (param1.width - param2.right);
            _loc16_ = param3 * _loc16_ / (1 + _loc16_);
            _loc11_ = [0,_loc16_,_loc16_,param3];
         }
         var _loc14_:Matrix = new Matrix();
         var _loc15_:int = 0;
         while(_loc15_ < 3)
         {
            _loc17_ = 0;
            while(_loc17_ < 3)
            {
               _loc12_ = new Rectangle(_loc9_[_loc15_],_loc8_[_loc17_],_loc9_[_loc15_ + 1] - _loc9_[_loc15_],_loc8_[_loc17_ + 1] - _loc8_[_loc17_]);
               _loc13_ = new Rectangle(_loc11_[_loc15_],_loc10_[_loc17_],_loc11_[_loc15_ + 1] - _loc11_[_loc15_],_loc10_[_loc17_ + 1] - _loc10_[_loc17_]);
               _loc18_ = int(tileIndice[_loc17_ * 3 + _loc15_]);
               if(_loc18_ != -1 && (param6 & 1 << _loc18_) != 0)
               {
                  _loc19_ = tileBitmap(param1,_loc12_,_loc13_.width,_loc13_.height);
                  _loc7_.copyPixels(_loc19_,_loc19_.rect,_loc13_.topLeft);
                  _loc19_.dispose();
               }
               else
               {
                  _loc14_.identity();
                  _loc14_.a = _loc13_.width / _loc12_.width;
                  _loc14_.d = _loc13_.height / _loc12_.height;
                  _loc14_.tx = _loc13_.x - _loc12_.x * _loc14_.a;
                  _loc14_.ty = _loc13_.y - _loc12_.y * _loc14_.d;
                  _loc7_.draw(param1,_loc14_,null,null,_loc13_,param5);
               }
               _loc17_++;
            }
            _loc15_++;
         }
         return _loc7_;
      }
      
      public static function tileBitmap(param1:BitmapData, param2:Rectangle, param3:int, param4:int) : BitmapData
      {
         var _loc10_:int = 0;
         if(param3 == 0 || param4 == 0)
         {
            return new BitmapData(1,1,param1.transparent,0);
         }
         var _loc5_:BitmapData = new BitmapData(param3,param4,param1.transparent,0);
         var _loc6_:int = Math.ceil(param3 / param2.width);
         var _loc7_:int = Math.ceil(param4 / param2.height);
         var _loc8_:Point = new Point();
         var _loc9_:int = 0;
         while(_loc9_ < _loc6_)
         {
            _loc10_ = 0;
            while(_loc10_ < _loc7_)
            {
               _loc8_.x = _loc9_ * param2.width;
               _loc8_.y = _loc10_ * param2.height;
               _loc5_.copyPixels(param1,param2,_loc8_);
               _loc10_++;
            }
            _loc9_++;
         }
         return _loc5_;
      }
      
      public static function displayObjectToGObject(param1:DisplayObject) : GObject
      {
         while(param1 != null && !(param1 is Stage))
         {
            if(param1 is DisplayObject)
            {
               return GObject.cast(param1);
            }
            param1 = param1.parent;
         }
         return null;
      }
      
      public static function clamp(param1:Number, param2:Number, param3:Number) : Number
      {
         if(isNaN(param1) || param1 < param2)
         {
            param1 = param2;
         }
         else if(param1 > param3)
         {
            param1 = param3;
         }
         return param1;
      }
      
      public static function clamp01(param1:Number) : Number
      {
         if(isNaN(param1))
         {
            param1 = 0;
         }
         else if(param1 > 1)
         {
            param1 = 1;
         }
         else if(param1 < 0)
         {
            param1 = 0;
         }
         return param1;
      }
      
      public static function lerp(param1:Number, param2:Number, param3:Number) : Number
      {
         return param1 + param3 * (param2 - param1);
      }
      
      public static function distance(param1:Number, param2:Number, param3:Number, param4:Number) : Number
      {
         return Math.sqrt(Math.pow(param1 - param3,2) + Math.pow(param2 - param4,2));
      }
      
      public static function repeat(param1:Number, param2:Number) : Number
      {
         return param1 - Math.floor(param1 / param2) * param2;
      }
      
      public static function pointLineDistance(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Boolean) : Number
      {
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc8_:Number = param5 - param3;
         var _loc9_:Number = param6 - param4;
         var _loc10_:Number = _loc8_ * _loc8_ + _loc9_ * _loc9_;
         var _loc11_:Number = ((param1 - param3) * _loc8_ + (param2 - param4) * _loc9_) / _loc10_;
         if(!param7)
         {
            _loc12_ = param3 + _loc11_ * _loc8_;
            _loc13_ = param4 + _loc11_ * _loc9_;
         }
         else if(_loc10_ != 0)
         {
            if(_loc11_ < 0)
            {
               _loc12_ = param3;
               _loc13_ = param4;
            }
            else if(_loc11_ > 1)
            {
               _loc12_ = param5;
               _loc13_ = param6;
            }
            else
            {
               _loc12_ = param3 + _loc11_ * _loc8_;
               _loc13_ = param4 + _loc11_ * _loc9_;
            }
         }
         else
         {
            _loc12_ = param3;
            _loc13_ = param4;
         }
         _loc8_ = param1 - _loc12_;
         _loc9_ = param2 - _loc13_;
         return Math.sqrt(_loc8_ * _loc8_ + _loc9_ * _loc9_);
      }
   }
}

