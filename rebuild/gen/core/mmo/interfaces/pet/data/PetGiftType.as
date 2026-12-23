// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetGiftType
   {
      
      private static var sLock:Boolean = true;
      
      private static var sValue:PetGiftType = null;
      
      private static var sValues:Vector.<PetGiftType> = new Vector.<PetGiftType>();
      
      public static const YI_WU_SHI_CHU:PetGiftType = enum__(0,"一无是处");
      
      public static const SHI_FEN_CHANG_JIAN:PetGiftType = enum__(1,"十分常见");
      
      public static const BAI_LI_TIAO_YI:PetGiftType = enum__(2,"百里挑一");
      
      public static const QIAN_ZAI_NAN_FENG:PetGiftType = enum__(3,"千载难逢");
      
      public static const WAN_ZHONG_ZHU_MU:PetGiftType = enum__(4,"万众瞩目");
      
      public static const WANG_ZHE_WU_DI:PetGiftType = enum__(5,"王者无敌");
      
      public static const CHAO_FAN_RU_SHENG:PetGiftType = enum__(6,"超凡入圣");
      
      private var _id:int;
      
      private var _name:String;
      
      public function PetGiftType()
      {
         super();
         if(sLock)
         {
            throw new Error("Can\'t not construct outer.");
         }
      }
      
      public static function values() : Vector.<PetGiftType>
      {
         return sValues.concat();
      }
      
      public static function valueOf(param1:int) : PetGiftType
      {
         var _loc2_:PetGiftType = null;
         for each(_loc2_ in sValues)
         {
            if(_loc2_._id == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      private static function enum__(param1:int, param2:String) : PetGiftType
      {
         sLock = false;
         sValue = new PetGiftType();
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
         return "[PetGiftType id: " + this._id + ", name: " + this._name + "]";
      }
   }
}

