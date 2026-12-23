// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import com.adobe.utils.StringUtil;
   
   public class PetSacredEquipment
   {
      
      private var _sacredEquipmentSlots:Vector.<PetSacredEquipmentSlot>;
      
      public function PetSacredEquipment()
      {
         super();
      }
      
      public static function parseDefineStr(param1:String) : PetSacredEquipment
      {
         if(StringUtil.isNullOrEmpty(param1))
         {
            throw new Error("Invalid PetSacredEquipment defineStr: " + param1);
         }
         var _loc2_:PetSacredEquipment = new PetSacredEquipment();
         _loc2_._sacredEquipmentSlots = new Vector.<PetSacredEquipmentSlot>();
         _loc2_._sacredEquipmentSlots.push(PetSacredEquipmentSlot.parseServerInfo(param1));
         return _loc2_;
      }
      
      public static function parseDefineStrAllowDefault(param1:String) : PetSacredEquipment
      {
         if(StringUtil.isNullOrEmpty(param1))
         {
            throw new Error("Invalid PetSacredEquipment defineStr: " + param1);
         }
         var _loc2_:PetSacredEquipment = new PetSacredEquipment();
         _loc2_._sacredEquipmentSlots = new Vector.<PetSacredEquipmentSlot>();
         _loc2_._sacredEquipmentSlots.push(PetSacredEquipmentSlot.parseDefineStrAllowDefault(param1));
         return _loc2_;
      }
      
      public function get slotLength() : int
      {
         return this._sacredEquipmentSlots.length;
      }
      
      public function get slots() : Vector.<PetSacredEquipmentSlot>
      {
         return this._sacredEquipmentSlots;
      }
      
      public function getSlot(param1:int = 0) : PetSacredEquipmentSlot
      {
         return this._sacredEquipmentSlots[param1];
      }
   }
}

