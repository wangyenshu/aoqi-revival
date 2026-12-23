// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetEvoableType
   {
      
      private static var sLock:Boolean = true;
      
      private static var sValue:PetEvoableType = null;
      
      private static var sValues:Vector.<PetEvoableType> = new Vector.<PetEvoableType>();
      
      public static const SUPER:PetEvoableType = enum__(1,"超进化");
      
      public static const SUPER_GOD:PetEvoableType = enum__(2,"超神进化");
      
      public static const GOD_JOB:PetEvoableType = enum__(3,"神职进化");
      
      public static const LEGEND:PetEvoableType = enum__(4,"传说进化");
      
      private var _id:int;
      
      private var _name:String;
      
      public function PetEvoableType()
      {
         super();
         if(sLock)
         {
            throw new Error("Can\'t not construct outer.");
         }
      }
      
      public static function values() : Vector.<PetEvoableType>
      {
         return sValues.concat();
      }
      
      public static function valueOf(param1:int) : PetEvoableType
      {
         var _loc2_:PetEvoableType = null;
         for each(_loc2_ in sValues)
         {
            if(_loc2_._id == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      private static function enum__(param1:int, param2:String) : PetEvoableType
      {
         sLock = false;
         sValue = new PetEvoableType();
         sValue._id = param1;
         sValue._name = param2;
         sLock = true;
         sValues.push(sValue);
         return sValue;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function toString() : String
      {
         return "[PetEvoableType id: " + this._id + ", name: " + this._name + "]";
      }
   }
}

