// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.equipment4pet
{
   public class E4PSlotParser
   {
      
      public static const CAN_NOT_USE:int = -1;
      
      public static const EMPTY:int = 0;
      
      public static const EQUIP:int = 1;
      
      private var _slotState:int;
      
      private var _equipment:Equipment4Pet;
      
      public function E4PSlotParser(param1:int, param2:Equipment4Pet = null)
      {
         super();
         this._slotState = param1;
         this._equipment = param2;
      }
      
      public static function parseFromStr(param1:String) : E4PSlotParser
      {
         if(param1 == "-1")
         {
            return new E4PSlotParser(EMPTY);
         }
         if(param1 == null || param1 == "0" || param1.length == 0)
         {
            return new E4PSlotParser(0);
         }
         return new E4PSlotParser(EQUIP,Equipment4Pet.createFromString(param1));
      }
      
      public function unable() : Boolean
      {
         return this._slotState != EQUIP;
      }
      
      public function get equipment() : Equipment4Pet
      {
         return this._equipment;
      }
      
      public function get slotState() : int
      {
         return this._slotState;
      }
   }
}

