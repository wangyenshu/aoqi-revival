// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetAttackType
   {
      
      private static const SPECIAL_CONSTRUCTORS:Object = {};
      
      private static var sLock:Boolean = true;
      
      private static var sValue:PetAttackType = null;
      
      private static var sValues:Vector.<PetAttackType> = new Vector.<PetAttackType>();
      
      public static const PHYSICS:PetAttackType = enum__("物攻",0);
      
      public static const MAGIC:PetAttackType = enum__("魔攻",0);
      
      public static const SUPER_PHYSICS:PetAttackType = enum__("超物攻",1);
      
      public static const SUPER_MAGIC:PetAttackType = enum__("超魔攻",1);
      
      private var _index:int;
      
      private var _name:String;
      
      private var _era:int;
      
      public function PetAttackType(param1:Object = null)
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
      
      public static function values() : Vector.<PetAttackType>
      {
         return sValues.concat();
      }
      
      public static function valueOf(param1:int) : PetAttackType
      {
         if(param1 >= 0 && param1 < sValues.length)
         {
            return sValues[param1];
         }
         return null;
      }
      
      public static function valueOfId(param1:int) : PetAttackType
      {
         return valueOf(param1 - 1);
      }
      
      private static function enum__(param1:String, param2:int) : PetAttackType
      {
         sLock = false;
         sValue = new PetAttackType();
         sValue._name = param1;
         sValue._era = param2;
         sValue._index = sValues.length;
         sLock = true;
         sValues.push(sValue);
         return sValue;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get id() : int
      {
         return this._index + 1;
      }
      
      public function get era() : int
      {
         return this._era;
      }
      
      public function toString() : String
      {
         return "[PetAttackType index: " + this._index + ", name: " + this._name + "]";
      }
   }
}

