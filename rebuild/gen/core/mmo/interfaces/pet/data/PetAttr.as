// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import flash.utils.Dictionary;
   
   public class PetAttr
   {
      
      private static const SPECIAL_CONSTRUCTORS:Object = {};
      
      private static var sLock:Boolean = true;
      
      private static var sValue:PetAttr = null;
      
      private static var sValues:Vector.<PetAttr> = new Vector.<PetAttr>();
      
      private static var sMapOfId:Dictionary = new Dictionary();
      
      public static const NORMAL:PetAttr = enum__(1,"普");
      
      public static const GRASS:PetAttr = enum__(2,"草");
      
      public static const WATER:PetAttr = enum__(3,"水");
      
      public static const FIRE:PetAttr = enum__(4,"火");
      
      public static const WIND:PetAttr = enum__(5,"风");
      
      public static const ELECTRIC:PetAttr = enum__(6,"电");
      
      public static const GROUND:PetAttr = enum__(7,"土");
      
      public static const DARK:PetAttr = enum__(8,"暗");
      
      public static const DRAGON:PetAttr = enum__(9,"龙");
      
      public static const ICE:PetAttr = enum__(10,"冰");
      
      public static const LIGHT:PetAttr = enum__(11,"光");
      
      public static const FLYING:PetAttr = enum__(12,"飞行");
      
      public static const MACHINE:PetAttr = enum__(13,"机械");
      
      public static const KONGFU:PetAttr = enum__(14,"武");
      
      public static const FOOD:PetAttr = enum__(15,"美食");
      
      public static const PSYCHIC:PetAttr = enum__(16,"超能");
      
      public static const ILLUSION:PetAttr = enum__(17,"幻化");
      
      public static const DEVIL:PetAttr = enum__(18,"恶魔");
      
      public static const CUTENESS:PetAttr = enum__(19,"萌");
      
      public static const MARS:PetAttr = enum__(20,"战神");
      
      public static const GOD_GRASS:PetAttr = enum__(21,"神草",true);
      
      public static const GOD_WATER:PetAttr = enum__(22,"神水",true);
      
      public static const GOD_FIRE:PetAttr = enum__(23,"神火",true);
      
      public static const GOD_DARK:PetAttr = enum__(24,"神暗",true);
      
      public static const GOD_LIGHT:PetAttr = enum__(25,"神光",true);
      
      public static const GOD_SOUL:PetAttr = enum__(26,"神灵",true);
      
      public static const GOD_INFINITE:PetAttr = enum__(27,"神无极",true);
      
      public static const GOD_FANTASY:PetAttr = enum__(28,"神幻",true);
      
      private var _index:int;
      
      private var _name:String;
      
      private var _id:int;
      
      private var _godAttr:Boolean;
      
      public function PetAttr(param1:Object = null)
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
      
      public static function values() : Vector.<PetAttr>
      {
         return sValues.concat();
      }
      
      public static function valueOf(param1:int) : PetAttr
      {
         if(param1 >= 0 && param1 < sValues.length)
         {
            return sValues[param1];
         }
         return null;
      }
      
      public static function valueOfId(param1:int) : PetAttr
      {
         return sMapOfId[param1];
      }
      
      private static function enum__(param1:int, param2:String, param3:Boolean = false) : PetAttr
      {
         sLock = false;
         sValue = new PetAttr();
         sValue._id = param1;
         sValue._name = param2;
         sValue._godAttr = param3;
         sValue._index = sValues.length;
         sLock = true;
         sValues.push(sValue);
         sMapOfId[param1] = sValue;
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
         return this._id;
      }
      
      public function isGodAttr() : Boolean
      {
         return this._godAttr;
      }
      
      public function toString() : String
      {
         return "[PetAttr index: " + this._index + ", name: " + this._name + "]";
      }
   }
}

