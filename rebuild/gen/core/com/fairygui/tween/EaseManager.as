// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.tween
{
   public class EaseManager
   {
      
      private static const _PiOver2:Number = Math.PI * 0.5;
      
      private static const _TwoPi:Number = Math.PI * 2;
      
      public function EaseManager()
      {
         super();
      }
      
      public static function evaluate(param1:int, param2:Number, param3:Number, param4:Number, param5:Number) : Number
      {
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         switch(param1)
         {
            case EaseType.Linear:
               return param2 / param3;
            case EaseType.SineIn:
               return -Math.cos(param2 / param3 * _PiOver2) + 1;
            case EaseType.SineOut:
               return Math.sin(param2 / param3 * _PiOver2);
            case EaseType.SineInOut:
               return -0.5 * (Math.cos(Math.PI * param2 / param3) - 1);
            case EaseType.QuadIn:
               param2 = param2 / param3;
               return param2 * param2;
            case EaseType.QuadOut:
               param2 = param2 / param3;
               return -param2 * (param2 - 2);
            case EaseType.QuadInOut:
               param2 = param2 / (param3 * 0.5);
               if(param2 < 1)
               {
                  return 0.5 * param2 * param2;
               }
               return -0.5 * (--param2 * (param2 - 2) - 1);
               break;
            case EaseType.CubicIn:
               param2 = param2 / param3;
               return param2 * param2 * param2;
            case EaseType.CubicOut:
               param2 = param2 / param3 - 1;
               return param2 * param2 * param2 + 1;
            case EaseType.CubicInOut:
               param2 = param2 / (param3 * 0.5);
               if(param2 < 1)
               {
                  return 0.5 * param2 * param2 * param2;
               }
               return 0.5 * ((param2 = param2 - 2) * param2 * param2 + 2);
               break;
            case EaseType.QuartIn:
               param2 = param2 / param3;
               return param2 * param2 * param2 * param2;
            case EaseType.QuartOut:
               param2 = param2 / param3 - 1;
               return -(param2 * param2 * param2 * param2 - 1);
            case EaseType.QuartInOut:
               param2 = param2 / (param3 * 0.5);
               if(param2 < 1)
               {
                  return 0.5 * param2 * param2 * param2 * param2;
               }
               return -0.5 * ((param2 = param2 - 2) * param2 * param2 * param2 - 2);
               break;
            case EaseType.QuintIn:
               param2 = param2 / param3;
               return param2 * param2 * param2 * param2 * param2;
            case EaseType.QuintOut:
               param2 = param2 / param3 - 1;
               return param2 * param2 * param2 * param2 * param2 + 1;
            case EaseType.QuintInOut:
               param2 = param2 / (param3 * 0.5);
               if(param2 < 1)
               {
                  return 0.5 * param2 * param2 * param2 * param2 * param2;
               }
               return 0.5 * ((param2 = param2 - 2) * param2 * param2 * param2 * param2 + 2);
               break;
            case EaseType.ExpoIn:
               return param2 == 0 ? 0 : Math.pow(2,10 * (param2 / param3 - 1));
            case EaseType.ExpoOut:
               if(param2 == param3)
               {
                  return 1;
               }
               return -Math.pow(2,-10 * param2 / param3) + 1;
               break;
            case EaseType.ExpoInOut:
               if(param2 == 0)
               {
                  return 0;
               }
               if(param2 == param3)
               {
                  return 1;
               }
               param2 = param2 / (param3 * 0.5);
               if(param2 < 1)
               {
                  return 0.5 * Math.pow(2,10 * (param2 - 1));
               }
               return 0.5 * (-Math.pow(2,-10 * --param2) + 2);
               break;
            case EaseType.CircIn:
               return -(Math.sqrt(1 - (param2 = param2 / param3) * param2) - 1);
            case EaseType.CircOut:
               return Math.sqrt(1 - (param2 = param2 / param3 - 1) * param2);
            case EaseType.CircInOut:
               param2 = param2 / (param3 * 0.5);
               if(param2 < 1)
               {
                  return -0.5 * (Math.sqrt(1 - param2 * param2) - 1);
               }
               return 0.5 * (Math.sqrt(1 - (param2 = param2 - 2) * param2) + 1);
               break;
            case EaseType.ElasticIn:
               if(param2 == 0)
               {
                  return 0;
               }
               param2 = param2 / param3;
               if(param2 == 1)
               {
                  return 1;
               }
               if(param5 == 0)
               {
                  param5 = param3 * 0.3;
               }
               if(param4 < 1)
               {
                  param4 = 1;
                  _loc6_ = param5 / 4;
               }
               else
               {
                  _loc6_ = param5 / _TwoPi * Math.asin(1 / param4);
               }
               return -(param4 * Math.pow(2,10 * (param2 = param2 - 1)) * Math.sin((param2 * param3 - _loc6_) * _TwoPi / param5));
               break;
            case EaseType.ElasticOut:
               if(param2 == 0)
               {
                  return 0;
               }
               param2 = param2 / param3;
               if(param2 == 1)
               {
                  return 1;
               }
               if(param5 == 0)
               {
                  param5 = param3 * 0.3;
               }
               if(param4 < 1)
               {
                  param4 = 1;
                  _loc7_ = param5 / 4;
               }
               else
               {
                  _loc7_ = param5 / _TwoPi * Math.asin(1 / param4);
               }
               return param4 * Math.pow(2,-10 * param2) * Math.sin((param2 * param3 - _loc7_) * _TwoPi / param5) + 1;
               break;
            case EaseType.ElasticInOut:
               if(param2 == 0)
               {
                  return 0;
               }
               param2 = param2 / (param3 * 0.5);
               if(param2 == 2)
               {
                  return 1;
               }
               if(param5 == 0)
               {
                  param5 = param3 * (0.3 * 1.5);
               }
               if(param4 < 1)
               {
                  param4 = 1;
                  _loc8_ = param5 / 4;
               }
               else
               {
                  _loc8_ = param5 / _TwoPi * Math.asin(1 / param4);
               }
               if(param2 < 1)
               {
                  return -0.5 * (param4 * Math.pow(2,10 * (param2 = param2 - 1)) * Math.sin((param2 * param3 - _loc8_) * _TwoPi / param5));
               }
               return param4 * Math.pow(2,-10 * (param2 = param2 - 1)) * Math.sin((param2 * param3 - _loc8_) * _TwoPi / param5) * 0.5 + 1;
               break;
            case EaseType.BackIn:
               param2 = param2 / param3;
               return param2 * param2 * ((param4 + 1) * param2 - param4);
            case EaseType.BackOut:
               param2 = param2 / param3 - 1;
               return param2 * param2 * ((param4 + 1) * param2 + param4) + 1;
            case EaseType.BackInOut:
               param2 = param2 / (param3 * 0.5);
               if(param2 < 1)
               {
                  return 0.5 * (param2 * param2 * (((param4 = param4 * 1.525) + 1) * param2 - param4));
               }
               return 0.5 * ((param2 = param2 - 2) * param2 * (((param4 = param4 * 1.525) + 1) * param2 + param4) + 2);
               break;
            case EaseType.BounceIn:
               return Bounce.easeIn(param2,param3);
            case EaseType.BounceOut:
               return Bounce.easeOut(param2,param3);
            case EaseType.BounceInOut:
               return Bounce.easeInOut(param2,param3);
            default:
               param2 = param2 / param3;
               return -param2 * (param2 - 2);
         }
      }
   }
}

class Bounce
{
   
   public function Bounce()
   {
      super();
   }
   
   public static function easeIn(param1:Number, param2:Number) : Number
   {
      return 1 - easeOut(param2 - param1,param2);
   }
   
   public static function easeOut(param1:Number, param2:Number) : Number
   {
      param1 = param1 / param2;
      if(param1 < 1 / 2.75)
      {
         return 7.5625 * param1 * param1;
      }
      if(param1 < 2 / 2.75)
      {
         return 7.5625 * (param1 = param1 - 1.5 / 2.75) * param1 + 0.75;
      }
      if(param1 < 2.5 / 2.75)
      {
         return 7.5625 * (param1 = param1 - 2.25 / 2.75) * param1 + 0.9375;
      }
      return 7.5625 * (param1 = param1 - 2.625 / 2.75) * param1 + 0.984375;
   }
   
   public static function easeInOut(param1:Number, param2:Number) : Number
   {
      if(param1 < param2 * 0.5)
      {
         return easeIn(param1 * 2,param2) * 0.5;
      }
      return easeOut(param1 * 2 - param2,param2) * 0.5 + 0.5;
   }
}
