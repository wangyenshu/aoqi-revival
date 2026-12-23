// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.adobe.utils
{
   public class ArrayUtil
   {
      
      public function ArrayUtil()
      {
         super();
      }
      
      public static function arrayContainsValue(param1:Array, param2:Object) : Boolean
      {
         return param1.indexOf(param2) != -1;
      }
      
      public static function removeValueFromArray(param1:Array, param2:Object) : void
      {
         var _loc3_:uint = param1.length;
         var _loc4_:Number = _loc3_;
         while(_loc4_ > -1)
         {
            if(param1[_loc4_] === param2)
            {
               param1.splice(_loc4_,1);
            }
            _loc4_--;
         }
      }
      
      public static function createUniqueCopy(param1:Array) : Array
      {
         var _loc4_:Object = null;
         var _loc2_:Array = new Array();
         var _loc3_:Number = param1.length;
         var _loc5_:uint = 0;
         while(_loc5_ < _loc3_)
         {
            _loc4_ = param1[_loc5_];
            if(!ArrayUtil.arrayContainsValue(_loc2_,_loc4_))
            {
               _loc2_.push(_loc4_);
            }
            _loc5_++;
         }
         return _loc2_;
      }
      
      public static function copyArray(param1:Array) : Array
      {
         return param1.slice();
      }
      
      public static function arraysAreEqual(param1:Array, param2:Array) : Boolean
      {
         if(param1.length != param2.length)
         {
            return false;
         }
         var _loc3_:Number = param1.length;
         var _loc4_:Number = 0;
         while(_loc4_ < _loc3_)
         {
            if(param1[_loc4_] !== param2[_loc4_])
            {
               return false;
            }
            _loc4_++;
         }
         return true;
      }
      
      public static function randomSort(param1:Array) : void
      {
         var arr:Array = param1;
         var sortFunction:Function = function(param1:Object, param2:Object):int
         {
            return Math.pow(-1,Math.floor(Math.random() * 2));
         };
         arr.sort(sortFunction);
      }
      
      public static function sum(param1:Array) : Number
      {
         var _loc2_:Number = 0;
         var _loc3_:uint = param1.length;
         while(Boolean(_loc3_--))
         {
            _loc2_ += param1[_loc3_];
         }
         return _loc2_;
      }
      
      public static function average(param1:Array) : Number
      {
         if(param1.length == 0)
         {
            return 0;
         }
         return sum(param1) / param1.length;
      }
      
      public static function containsAll(param1:Array, param2:Array) : Boolean
      {
         var _loc3_:uint = param2.length;
         while(Boolean(_loc3_--))
         {
            if(param1.indexOf(param2[_loc3_]) == -1)
            {
               return false;
            }
         }
         return true;
      }
      
      public static function containsAny(param1:Array, param2:Array) : Boolean
      {
         var _loc3_:uint = param2.length;
         while(Boolean(_loc3_--))
         {
            if(param1.indexOf(param2[_loc3_]) > -1)
            {
               return true;
            }
         }
         return false;
      }
      
      public static function getHighestValue(param1:Array) : Number
      {
         return param1[param1.sort(Array.RETURNINDEXEDARRAY | Array.NUMERIC)[param1.length - 1]];
      }
      
      public static function getLowestValue(param1:Array) : Number
      {
         return param1[param1.sort(Array.RETURNINDEXEDARRAY | Array.NUMERIC)[0]];
      }
      
      public static function reduce(param1:Array, param2:Function, param3:*) : *
      {
         var _loc4_:* = param3;
         var _loc5_:* = 0;
         while(_loc5_ < param1.length)
         {
            _loc4_ = param2(_loc4_,param1[_loc5_],_loc5_,param1);
            _loc5_++;
         }
         return _loc4_;
      }
      
      public static function includes(param1:Array, param2:*, param3:int = 0) : Boolean
      {
         return param1.indexOf(param2,param3) != -1;
      }
      
      public static function fill(param1:Array, param2:*, param3:int = 0, param4:int = -1) : Array
      {
         param3 = param3 < 0 ? int(param1.length + param3) : param3;
         param4 = param4 < 0 ? int(param1.length + param4) : param4;
         var _loc5_:int = param3;
         while(_loc5_ <= param4)
         {
            param1[_loc5_] = param2;
            _loc5_++;
         }
         return param1;
      }
   }
}

