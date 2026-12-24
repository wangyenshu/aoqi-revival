// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.display
{
   import com.fairygui.FillMethod;
   import com.fairygui.FillOrigin;
   
   public class FillUtils
   {
      
      public function FillUtils()
      {
         super();
      }
      
      public static function fillImage(param1:Number, param2:Number, param3:String, param4:int, param5:Boolean, param6:Number) : Array
      {
         var _loc7_:Array = null;
         if(param6 <= 0)
         {
            return [0,0,0,0,0,0,0,0];
         }
         if(param6 >= 0.9999)
         {
            return [0,0,param1,0,param1,param2,0,param2];
         }
         switch(param3)
         {
            case FillMethod.Horizontal:
               _loc7_ = fillHorizontal(param1,param2,param4,param6);
               break;
            case FillMethod.Vertical:
               _loc7_ = fillVertical(param1,param2,param4,param6);
               break;
            case FillMethod.Radial90:
               _loc7_ = fillRadial90(param1,param2,param4,param5,param6);
               break;
            case FillMethod.Radial180:
               _loc7_ = fillRadial180(param1,param2,param4,param5,param6);
               break;
            case FillMethod.Radial360:
               _loc7_ = fillRadial360(param1,param2,param4,param5,param6);
         }
         return _loc7_;
      }
      
      private static function fillHorizontal(param1:Number, param2:Number, param3:int, param4:Number) : Array
      {
         var _loc5_:Number = param1 * param4;
         if(param3 == FillOrigin.Left || param3 == FillOrigin.Top)
         {
            return [0,0,_loc5_,0,_loc5_,param2,0,param2];
         }
         return [param1,0,param1,param2,param1 - _loc5_,param2,param1 - _loc5_,0];
      }
      
      private static function fillVertical(param1:Number, param2:Number, param3:int, param4:Number) : Array
      {
         var _loc5_:Number = param2 * param4;
         if(param3 == FillOrigin.Left || param3 == FillOrigin.Top)
         {
            return [0,0,0,_loc5_,param1,_loc5_,param1,0];
         }
         return [0,param2,param1,param2,param1,param2 - _loc5_,0,param2 - _loc5_];
      }
      
      private static function fillRadial90(param1:Number, param2:Number, param3:int, param4:Boolean, param5:Number) : Array
      {
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Array = null;
         if(param4 && (param3 == FillOrigin.TopRight || param3 == FillOrigin.BottomLeft) || !param4 && (param3 == FillOrigin.TopLeft || param3 == FillOrigin.BottomRight))
         {
            param5 = 1 - param5;
         }
         _loc6_ = Math.tan(Math.PI / 2 * param5);
         _loc8_ = param1 * _loc6_;
         _loc7_ = (_loc8_ - param2) / _loc8_;
         switch(param3)
         {
            case FillOrigin.TopLeft:
               if(param4)
               {
                  if(_loc8_ <= param2)
                  {
                     _loc9_ = [0,0,param1,_loc8_,param1,0];
                  }
                  else
                  {
                     _loc9_ = [0,0,param1 * (1 - _loc7_),param2,param1,param2,param1,0];
                  }
               }
               else if(_loc8_ <= param2)
               {
                  _loc9_ = [0,0,param1,_loc8_,param1,param2,0,param2];
               }
               else
               {
                  _loc9_ = [0,0,param1 * (1 - _loc7_),param2,0,param2];
               }
               break;
            case FillOrigin.TopRight:
               if(param4)
               {
                  if(_loc8_ <= param2)
                  {
                     _loc9_ = [param1,0,0,_loc8_,0,param2,param1,param2];
                  }
                  else
                  {
                     _loc9_ = [param1,0,param1 * _loc7_,param2,param1,param2];
                  }
               }
               else if(_loc8_ <= param2)
               {
                  _loc9_ = [param1,0,0,_loc8_,0,0];
               }
               else
               {
                  _loc9_ = [param1,0,param1 * _loc7_,param2,0,param2,0,0];
               }
               break;
            case FillOrigin.BottomLeft:
               if(param4)
               {
                  if(_loc8_ <= param2)
                  {
                     _loc9_ = [0,param2,param1,param2 - _loc8_,param1,0,0,0];
                  }
                  else
                  {
                     _loc9_ = [0,param2,param1 * (1 - _loc7_),0,0,0];
                  }
               }
               else if(_loc8_ <= param2)
               {
                  _loc9_ = [0,param2,param1,param2 - _loc8_,param1,param2];
               }
               else
               {
                  _loc9_ = [0,param2,param1 * (1 - _loc7_),0,param1,0,param1,param2];
               }
               break;
            case FillOrigin.BottomRight:
               if(param4)
               {
                  if(_loc8_ <= param2)
                  {
                     _loc9_ = [param1,param2,0,param2 - _loc8_,0,param2];
                  }
                  else
                  {
                     _loc9_ = [param1,param2,param1 * _loc7_,0,0,0,0,param2];
                  }
               }
               else if(_loc8_ <= param2)
               {
                  _loc9_ = [param1,param2,0,param2 - _loc8_,0,0,param1,0];
               }
               else
               {
                  _loc9_ = [param1,param2,param1 * _loc7_,0,param1,0];
               }
         }
         return _loc9_;
      }
      
      private static function movePoints(param1:Array, param2:Number, param3:Number) : void
      {
         var _loc4_:int = int(param1.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            param1[_loc5_] += param2;
            param1[_loc5_ + 1] += param3;
            _loc5_ += 2;
         }
      }
      
      private static function fillRadial180(param1:Number, param2:Number, param3:int, param4:Boolean, param5:Number) : Array
      {
         var _loc6_:Array = null;
         switch(param3)
         {
            case FillOrigin.Top:
               if(param5 <= 0.5)
               {
                  param5 /= 0.5;
                  _loc6_ = fillRadial90(param1 / 2,param2,param4 ? FillOrigin.TopLeft : FillOrigin.TopRight,param4,param5);
                  if(param4)
                  {
                     movePoints(_loc6_,param1 / 2,0);
                  }
               }
               else
               {
                  param5 = (param5 - 0.5) / 0.5;
                  _loc6_ = fillRadial90(param1 / 2,param2,param4 ? FillOrigin.TopRight : FillOrigin.TopLeft,param4,param5);
                  if(param4)
                  {
                     _loc6_.push(param1,param2,param1,0);
                  }
                  else
                  {
                     movePoints(_loc6_,param1 / 2,0);
                     _loc6_.push(0,param2,0,0);
                  }
               }
               break;
            case FillOrigin.Bottom:
               if(param5 <= 0.5)
               {
                  param5 /= 0.5;
                  _loc6_ = fillRadial90(param1 / 2,param2,param4 ? FillOrigin.BottomRight : FillOrigin.BottomLeft,param4,param5);
                  if(!param4)
                  {
                     movePoints(_loc6_,param1 / 2,0);
                  }
               }
               else
               {
                  param5 = (param5 - 0.5) / 0.5;
                  _loc6_ = fillRadial90(param1 / 2,param2,param4 ? FillOrigin.BottomLeft : FillOrigin.BottomRight,param4,param5);
                  if(param4)
                  {
                     movePoints(_loc6_,param1 / 2,0);
                     _loc6_.push(0,0,0,param2);
                  }
                  else
                  {
                     _loc6_.push(param1,0,param1,param2);
                  }
               }
               break;
            case FillOrigin.Left:
               if(param5 <= 0.5)
               {
                  param5 /= 0.5;
                  _loc6_ = fillRadial90(param1,param2 / 2,param4 ? FillOrigin.BottomLeft : FillOrigin.TopLeft,param4,param5);
                  if(!param4)
                  {
                     movePoints(_loc6_,0,param2 / 2);
                  }
               }
               else
               {
                  param5 = (param5 - 0.5) / 0.5;
                  _loc6_ = fillRadial90(param1,param2 / 2,param4 ? FillOrigin.TopLeft : FillOrigin.BottomLeft,param4,param5);
                  if(param4)
                  {
                     movePoints(_loc6_,0,param2 / 2);
                     _loc6_.push(param1,0,0,0);
                  }
                  else
                  {
                     _loc6_.push(param1,param2,0,param2);
                  }
               }
               break;
            case FillOrigin.Right:
               if(param5 <= 0.5)
               {
                  param5 /= 0.5;
                  _loc6_ = fillRadial90(param1,param2 / 2,param4 ? FillOrigin.TopRight : FillOrigin.BottomRight,param4,param5);
                  if(param4)
                  {
                     movePoints(_loc6_,0,param2 / 2);
                  }
               }
               else
               {
                  param5 = (param5 - 0.5) / 0.5;
                  _loc6_ = fillRadial90(param1,param2 / 2,param4 ? FillOrigin.BottomRight : FillOrigin.TopRight,param4,param5);
                  if(param4)
                  {
                     _loc6_.push(0,param2,param1,param2);
                  }
                  else
                  {
                     movePoints(_loc6_,0,param2 / 2);
                     _loc6_.push(0,0,param1,0);
                  }
               }
         }
         return _loc6_;
      }
      
      private static function fillRadial360(param1:Number, param2:Number, param3:int, param4:Boolean, param5:Number) : Array
      {
         var _loc6_:Array = null;
         switch(param3)
         {
            case FillOrigin.Top:
               if(param5 <= 0.5)
               {
                  param5 /= 0.5;
                  _loc6_ = fillRadial180(param1 / 2,param2,param4 ? FillOrigin.Left : FillOrigin.Right,param4,param5);
                  if(param4)
                  {
                     movePoints(_loc6_,param1 / 2,0);
                  }
               }
               else
               {
                  param5 = (param5 - 0.5) / 0.5;
                  _loc6_ = fillRadial180(param1 / 2,param2,param4 ? FillOrigin.Right : FillOrigin.Left,param4,param5);
                  if(param4)
                  {
                     _loc6_.push(param1,param2,param1,0,param1 / 2,0);
                  }
                  else
                  {
                     movePoints(_loc6_,param1 / 2,0);
                     _loc6_.push(0,param2,0,0,param1 / 2,0);
                  }
               }
               break;
            case FillOrigin.Bottom:
               if(param5 <= 0.5)
               {
                  param5 /= 0.5;
                  _loc6_ = fillRadial180(param1 / 2,param2,param4 ? FillOrigin.Right : FillOrigin.Left,param4,param5);
                  if(!param4)
                  {
                     movePoints(_loc6_,param1 / 2,0);
                  }
               }
               else
               {
                  param5 = (param5 - 0.5) / 0.5;
                  _loc6_ = fillRadial180(param1 / 2,param2,param4 ? FillOrigin.Left : FillOrigin.Right,param4,param5);
                  if(param4)
                  {
                     movePoints(_loc6_,param1 / 2,0);
                     _loc6_.push(0,0,0,param2,param1 / 2,param2);
                  }
                  else
                  {
                     _loc6_.push(param1,0,param1,param2,param1 / 2,param2);
                  }
               }
               break;
            case FillOrigin.Left:
               if(param5 <= 0.5)
               {
                  param5 /= 0.5;
                  _loc6_ = fillRadial180(param1,param2 / 2,param4 ? FillOrigin.Bottom : FillOrigin.Top,param4,param5);
                  if(!param4)
                  {
                     movePoints(_loc6_,0,param2 / 2);
                  }
               }
               else
               {
                  param5 = (param5 - 0.5) / 0.5;
                  _loc6_ = fillRadial180(param1,param2 / 2,param4 ? FillOrigin.Top : FillOrigin.Bottom,param4,param5);
                  if(param4)
                  {
                     movePoints(_loc6_,0,param2 / 2);
                     _loc6_.push(param1,0,0,0,0,param2 / 2);
                  }
                  else
                  {
                     _loc6_.push(param1,param2,0,param2,0,param2 / 2);
                  }
               }
               break;
            case FillOrigin.Right:
               if(param5 <= 0.5)
               {
                  param5 /= 0.5;
                  _loc6_ = fillRadial180(param1,param2 / 2,param4 ? FillOrigin.Top : FillOrigin.Bottom,param4,param5);
                  if(param4)
                  {
                     movePoints(_loc6_,0,param2 / 2);
                  }
               }
               else
               {
                  param5 = (param5 - 0.5) / 0.5;
                  _loc6_ = fillRadial180(param1,param2 / 2,param4 ? FillOrigin.Bottom : FillOrigin.Top,param4,param5);
                  if(param4)
                  {
                     _loc6_.push(0,param2,param1,param2,param1,param2 / 2);
                  }
                  else
                  {
                     movePoints(_loc6_,0,param2 / 2);
                     _loc6_.push(0,0,param1,0,param1,param2 / 2);
                  }
               }
         }
         return _loc6_;
      }
   }
}

