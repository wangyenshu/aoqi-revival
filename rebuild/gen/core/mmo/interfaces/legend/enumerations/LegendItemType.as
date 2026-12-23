// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.legend.enumerations
{
   public class LegendItemType
   {
      
      private static const SPECIAL_CONSTRUCTORS:Object = {};
      
      private static var sLock:Boolean = true;
      
      private static var sIndex:int = 0;
      
      private static var sValue:LegendItemType = null;
      
      private static var sValues:Vector.<LegendItemType> = new Vector.<LegendItemType>();
      
      public static const FRAGMENT:LegendItemType = enum__("碎片");
      
      public static const STONE:LegendItemType = enum__("石头");
      
      private var _index:int;
      
      private var _name:String;
      
      public function LegendItemType(param1:Object = null)
      {
         var _loc2_:String = null;
         var _loc3_:Function = null;
         super();
         if(sLock)
         {
            throw new Error("Can\'t not construct outer.");
         }
         if(param1 != null)
         {
            for(_loc2_ in param1)
            {
               _loc3_ = SPECIAL_CONSTRUCTORS[_loc2_];
               if(_loc3_ != null)
               {
                  if(_loc3_.length == 1)
                  {
                     this["_" + _loc2_] = _loc3_(param1[_loc2_]);
                  }
                  else
                  {
                     if(_loc3_.length != 2)
                     {
                        throw new Error("Not support constructor with params length: " + _loc3_.length);
                     }
                     this["_" + _loc2_] = _loc3_(this,param1[_loc2_]);
                  }
               }
               else
               {
                  this["_" + _loc2_] = param1[_loc2_];
               }
            }
         }
      }
      
      public static function values() : Vector.<LegendItemType>
      {
         return sValues.concat();
      }
      
      public static function valueOf(param1:int) : LegendItemType
      {
         if(param1 >= 0 && param1 < sValues.length)
         {
            return sValues[param1];
         }
         return null;
      }
      
      public static function valueOfId(param1:int) : LegendItemType
      {
         return valueOf(param1 - 1);
      }
      
      private static function enum__(param1:String) : LegendItemType
      {
         sLock = false;
         sValue = new LegendItemType();
         sValue._index = sIndex;
         sValue._name = param1;
         sLock = true;
         sValues.push(sValue);
         ++sIndex;
         return sValue;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function get id() : int
      {
         return this._index + 1;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function toString() : String
      {
         return "[LegendItemType index: " + this._index + ", name: " + this._name + "]";
      }
   }
}

