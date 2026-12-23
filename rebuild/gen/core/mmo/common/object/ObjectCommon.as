// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.object
{
   import flash.net.registerClassAlias;
   import flash.utils.ByteArray;
   import flash.utils.getQualifiedClassName;
   
   public class ObjectCommon
   {
      
      public function ObjectCommon()
      {
         super();
      }
      
      public static function assign(param1:Object, param2:Object) : Object
      {
         var _loc4_:String = null;
         var _loc3_:Object = param1;
         for(_loc4_ in param2)
         {
            try
            {
               _loc3_[_loc4_] = param2[_loc4_];
            }
            catch(err:Error)
            {
            }
         }
         return _loc3_;
      }
      
      public static function clone(param1:Object, param2:Boolean = false) : *
      {
         if(param2)
         {
            registerClassAlias(getQualifiedClassName(param1),param1.constructor as Class);
         }
         var _loc3_:ByteArray = new ByteArray();
         _loc3_.writeObject(param1);
         _loc3_.position = 0;
         return _loc3_.readObject();
      }
      
      public static function combine(param1:Object, param2:Object) : Object
      {
         var _loc4_:String = null;
         var _loc3_:Object = {};
         for(_loc4_ in param1)
         {
            _loc3_[_loc4_] = param1[_loc4_];
         }
         for(_loc4_ in param2)
         {
            _loc3_[_loc4_] = param2[_loc4_];
         }
         return _loc3_;
      }
      
      public static function contains(param1:Object, param2:Object) : Boolean
      {
         var _loc3_:String = null;
         for(_loc3_ in param1)
         {
            if(param1[_loc3_] == param2)
            {
               return true;
            }
         }
         return false;
      }
      
      public static function copy(param1:Object, param2:Object = null) : Object
      {
         var _loc3_:Object = null;
         if(param2 == null)
         {
            param2 = {};
         }
         if(param1 != null)
         {
            for(_loc3_ in param1)
            {
               param2[_loc3_] = param1[_loc3_];
            }
         }
         return param2;
      }
      
      public static function deepCopyAndInject(param1:*, param2:Function = null) : *
      {
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         if(param1 is Number || param1 is Boolean || param1 is String)
         {
            return param1;
         }
         if(param1 is Array)
         {
            _loc5_ = new Array((param1 as Array).length);
            _loc6_ = 0;
            while(_loc6_ < _loc5_.length)
            {
               _loc5_[_loc6_] = deepCopyAndInject(param1[_loc6_],param2);
               _loc6_++;
            }
            return _loc5_;
         }
         var _loc3_:Object = {};
         for(_loc4_ in param1)
         {
            _loc3_[_loc4_] = deepCopyAndInject(param1[_loc4_],param2);
         }
         if(param2 != null)
         {
            param2(_loc3_);
         }
         return _loc3_;
      }
      
      public static function getKeys(param1:Object) : Array
      {
         var _loc3_:String = null;
         var _loc2_:Array = new Array();
         for(_loc3_ in param1)
         {
            _loc2_.push(_loc3_);
         }
         return _loc2_;
      }
      
      public static function hasAnyProperties(param1:Object) : Boolean
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:* = param1;
         for each(_loc2_ in _loc4_)
         {
            return true;
         }
         return false;
      }
      
      public static function isEmpty(param1:*) : Boolean
      {
         var _loc2_:String = null;
         if(param1 == undefined)
         {
            return true;
         }
         if(param1 is Number)
         {
            return isNaN(param1);
         }
         if(param1 is Array || param1 is String)
         {
            return param1.length == 0;
         }
         if(param1 is Object)
         {
            var _loc3_:int = 0;
            var _loc4_:* = param1;
            for(_loc2_ in _loc4_)
            {
               return false;
            }
            return true;
         }
         return false;
      }
      
      public static function isNull(param1:Object) : Boolean
      {
         return param1 == null;
      }
      
      public static function isSimple(param1:Object) : Boolean
      {
         switch(typeof param1)
         {
            case "number":
            case "string":
            case "boolean":
               return true;
            case "object":
               return param1 is Date || param1 is Array;
            default:
               return false;
         }
      }
      
      public static function numProperties(param1:Object) : int
      {
         var _loc3_:Object = null;
         var _loc2_:int = 0;
         for each(_loc3_ in param1)
         {
            _loc2_++;
         }
         return _loc2_;
      }
   }
}

