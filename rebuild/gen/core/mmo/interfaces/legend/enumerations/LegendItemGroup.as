// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.legend.enumerations
{
   public class LegendItemGroup
   {
      
      private static const SPECIAL_CONSTRUCTORS:Object = {};
      
      private static var sLock:Boolean = true;
      
      private static var sIndex:int = 0;
      
      private static var sValue:LegendItemGroup = null;
      
      private static var sValues:Vector.<LegendItemGroup> = new Vector.<LegendItemGroup>();
      
      public static const ATTACK:LegendItemGroup = enum__("攻击",16711680);
      
      public static const DEFENSE:LegendItemGroup = enum__("防御",65280);
      
      public static const PROPERTY:LegendItemGroup = enum__("属性",16776960);
      
      public static const SPECIAL:LegendItemGroup = enum__("特殊",13369599);
      
      private var _index:int;
      
      private var _name:String;
      
      private var _color:uint;
      
      public function LegendItemGroup(param1:Object = null)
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
      
      public static function values() : Vector.<LegendItemGroup>
      {
         return sValues.concat();
      }
      
      public static function valueOf(param1:int) : LegendItemGroup
      {
         if(param1 >= 0 && param1 < sValues.length)
         {
            return sValues[param1];
         }
         return null;
      }
      
      public static function valueOfId(param1:int) : LegendItemGroup
      {
         return valueOf(param1 - 1);
      }
      
      private static function enum__(param1:String, param2:uint) : LegendItemGroup
      {
         sLock = false;
         sValue = new LegendItemGroup();
         sValue._index = sIndex;
         sValue._name = param1;
         sValue._color = param2;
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
      
      public function get color() : uint
      {
         return this._color;
      }
      
      public function get colorHtmlFormat() : String
      {
         return "#" + this._color.toString(16);
      }
      
      public function toString() : String
      {
         return "[LegendItemGroup index: " + this._index + ", name: " + this._name + "]";
      }
   }
}

