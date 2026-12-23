// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   
   public class McDigitHelper
   {
      
      private static const OriginalXName:String = "McDigitHelperOriginalX";
      
      private static const OriginalYName:String = "McDigitHelperOriginalY";
      
      public function McDigitHelper()
      {
         super();
      }
      
      public static function intToMC(param1:int, param2:Array, param3:Object = null) : void
      {
         var _loc8_:MovieClip = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc4_:Boolean = param3 == null ? true : Boolean(param3.needZero);
         var _loc5_:* = param3 == null ? true : param3.numByRight;
         var _loc6_:int = 0;
         var _loc7_:String = param1.toString();
         if(_loc4_)
         {
            while(_loc7_.length < param2.length)
            {
               _loc7_ = "0" + _loc7_;
            }
         }
         _loc6_ = param2.length - _loc7_.length;
         for each(_loc8_ in param2)
         {
            _loc9_ = param2.length - param2.indexOf(_loc8_) - 1;
            _loc10_ = _loc5_ == true ? int(_loc9_ - _loc6_) : _loc9_;
            _loc8_.visible = true;
            if(_loc10_ < 0 || _loc10_ >= _loc7_.length)
            {
               _loc8_.visible = false;
            }
            else
            {
               _loc8_.gotoAndStop(int(_loc7_.charAt(_loc10_)) + 1);
            }
         }
      }
      
      public static function intToMCAuto(param1:int, param2:Sprite, param3:Object = null, param4:String = "md") : void
      {
         var _loc5_:Array = [];
         pushToArray(param4,_loc5_,param2);
         intToMC(param1,_loc5_,param3);
      }
      
      public static function updateMcNum(param1:String, param2:int, param3:Sprite, param4:Boolean = false) : void
      {
         McDigitHelper.intToMCAuto(param2,param3,{
            "needZero":false,
            "numByRight":param4
         },param1);
      }
      
      public static function pushToArray(param1:String, param2:Array, param3:Sprite, param4:Function = null) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:int = 0;
         while(Boolean(1))
         {
            _loc6_ = Sprite(param3).getChildByName(param1 + _loc5_);
            if(_loc6_ == null)
            {
               break;
            }
            param2.push(_loc6_);
            if(param4 != null)
            {
               param4.apply(null,[_loc6_,_loc5_]);
            }
            _loc5_++;
         }
      }
      
      public static function intToMCAutoFitCenter(param1:String, param2:int, param3:Sprite) : void
      {
         var maxNum:int;
         var rightDigitX:Number;
         var num:MovieClip = null;
         var minDigit:MovieClip = null;
         var offset:Number = NaN;
         var digit:MovieClip = null;
         var prefix:String = param1;
         var value:int = param2;
         var container:Sprite = param3;
         var numElement:Array = [];
         pushToArray(prefix,numElement,container,function(param1:DisplayObject, param2:int):*
         {
            initOriginalXY(param1);
         });
         if(numElement.length == 0)
         {
            return;
         }
         maxNum = Math.pow(10,numElement.length) - 1;
         if(value > maxNum)
         {
            value = maxNum;
         }
         McDigitHelper.intToMC(value,numElement,{
            "needZero":false,
            "numByRight":false
         });
         rightDigitX = 0;
         for each(num in numElement)
         {
            if(num.visible)
            {
               rightDigitX = num.x;
               break;
            }
         }
         minDigit = numElement[0];
         offset = (minDigit.x - rightDigitX) / 2;
         for each(digit in numElement)
         {
            digit.x += offset;
         }
      }
      
      private static function initOriginalXY(param1:DisplayObject) : void
      {
         if(param1.hasOwnProperty(OriginalXName))
         {
            param1.x = param1[OriginalXName];
         }
         else
         {
            param1[OriginalXName] = param1.x;
         }
         if(param1.hasOwnProperty(OriginalYName))
         {
            param1.y = param1[OriginalYName];
         }
         else
         {
            param1[OriginalYName] = param1.y;
         }
      }
   }
}

