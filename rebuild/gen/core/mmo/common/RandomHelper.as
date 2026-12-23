// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   public class RandomHelper
   {
      
      public function RandomHelper()
      {
         super();
      }
      
      public static function randomArray(param1:Array) : void
      {
         var _loc4_:Object = null;
         var _loc2_:int = int(param1.length);
         var _loc3_:int = 0;
         var _loc5_:int = 0;
         _loc5_ = 0;
         while(_loc5_ < _loc2_)
         {
            _loc3_ = Math.floor(Math.random() * _loc2_);
            _loc4_ = param1[_loc5_];
            param1[_loc5_] = param1[_loc3_];
            param1[_loc3_] = _loc4_;
            _loc5_++;
         }
      }
      
      public static function randomArrayWiki(param1:Array) : void
      {
         var _loc4_:Object = null;
         var _loc2_:int = int(param1.length);
         var _loc3_:int = 0;
         var _loc5_:int = 0;
         _loc5_ = _loc2_ - 1;
         while(_loc5_ >= 0)
         {
            _loc3_ = Math.floor(Math.random() * _loc5_);
            _loc4_ = param1[_loc5_];
            param1[_loc5_] = param1[_loc3_];
            param1[_loc3_] = _loc4_;
            _loc5_--;
         }
      }
      
      public static function getRandomInt(param1:int, param2:int = 0) : int
      {
         var _loc3_:int = param1;
         var _loc4_:int = param2;
         if(param1 > param2)
         {
            _loc3_ = param2;
            _loc4_ = param1;
         }
         return _loc3_ + int((_loc4_ - _loc3_ + 1) * Math.random());
      }
      
      public static function getRandomNum(param1:Number, param2:Number = 0) : Number
      {
         var _loc3_:Number = param1;
         var _loc4_:Number = param2;
         if(param1 > param2)
         {
            _loc3_ = param2;
            _loc4_ = param1;
         }
         return _loc3_ + Number((_loc4_ - _loc3_ + 1) * Math.random());
      }
      
      public static function getRandomIntArray(param1:int, param2:int = 0, param3:int = 1) : Array
      {
         if(param1 < param2)
         {
            throw new Error(">>>MaxValue is smaller then MixValue!");
         }
         if(param1 - param2 < param3)
         {
            throw new Error(">>>ArrayLen is smaller then (MaxValue-MixValue)!");
         }
         var _loc4_:Array = [];
         var _loc5_:int = param2;
         while(_loc5_ < param1)
         {
            _loc4_.push(_loc5_);
            _loc5_++;
         }
         randomArray(_loc4_);
         randomArray(_loc4_);
         return _loc4_.slice(0,param3);
      }
      
      public static function getRandomElement(param1:Array) : *
      {
         var _loc2_:int = getRandomInt(param1.length - 1,0);
         return param1[_loc2_];
      }
      
      public static function getRandomElements(param1:Array, param2:int = 1, param3:Boolean = false) : Array
      {
         var _loc4_:int = int(param1.length);
         var _loc5_:Array = getRandomIntArray(_loc4_,0,param2);
         var _loc6_:Array = [];
         var _loc7_:int = 0;
         while(_loc7_ < _loc5_.length)
         {
            _loc6_.push(param1[_loc5_[_loc7_]]);
            _loc7_++;
         }
         if(!param3)
         {
            randomArray(_loc6_);
         }
         return _loc6_;
      }
      
      public static function getRandomPoints_Int(param1:int, param2:int, param3:int = 0, param4:int = -1) : Array
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc5_:Array = [];
         if(param2 <= 0 || param1 < param3 * param2 || param4 > 0 && param4 < param3)
         {
            return _loc5_;
         }
         if(param4 > 0 && param1 >= param4 * param2)
         {
            _loc6_ = 0;
            while(_loc6_ < param2)
            {
               _loc5_[_loc6_] = param4;
               _loc6_++;
            }
            return _loc5_;
         }
         var _loc8_:int = param1;
         if(param3 > 0)
         {
            _loc7_ = param3;
            _loc6_ = 0;
            while(_loc6_ < param2)
            {
               _loc5_[_loc6_] = _loc7_;
               _loc8_ -= _loc7_;
               if(_loc8_ <= 0)
               {
                  break;
               }
               _loc6_++;
            }
         }
         if(_loc8_ > 0)
         {
            _loc6_ = 0;
            while(_loc6_ < param2)
            {
               _loc7_ = int(_loc5_[_loc6_]);
               _loc9_ = Math.random() * _loc8_;
               _loc10_ = param4 - (_loc7_ + _loc9_);
               if(_loc10_ < 0)
               {
                  _loc9_ += _loc10_;
               }
               _loc5_[_loc6_] = _loc7_ + _loc9_;
               _loc8_ -= _loc9_;
               if(_loc8_ <= 0)
               {
                  break;
               }
               _loc6_++;
            }
         }
         if(_loc8_ > 0)
         {
            _loc11_ = _loc8_;
            _loc6_ = 0;
            while(_loc11_ > 0)
            {
               if(_loc5_[_loc6_] < param4)
               {
                  _loc5_[_loc6_] += 1;
                  _loc8_ -= 1;
                  if(_loc8_ <= 0)
                  {
                     break;
                  }
               }
               _loc6_++;
               if(_loc6_ >= param2)
               {
                  _loc6_ = 0;
                  _loc11_--;
               }
            }
         }
         randomArray(_loc5_);
         return _loc5_;
      }
   }
}

