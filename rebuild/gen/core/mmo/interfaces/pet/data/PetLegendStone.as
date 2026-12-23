// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetLegendStone
   {
      
      public static function FT_STATE_EMPTY(param1:PetLegendStoneSlot, ... rest):Boolean
      {
         return param1.state == PetLegendStoneSlot.SS_EMPTY;
      }
      private var _slots:Vector.<PetLegendStoneSlot>;
      
      private var _filters:Vector.<Function> = null;
      
      public function PetLegendStone(param1:String)
      {
         super();
         if(param1 == null || param1.length == 0)
         {
            throw new Error("Invalid legend stone slotSequence: " + param1);
         }
         this._slots = PetLegendStoneSlot.valuesOf(param1);
      }
      
      public static function valueFromStoneIds(param1:Array) : PetLegendStone
      {
         var _loc2_:Array = new Array(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            if(int(param1[_loc3_]) == 0)
            {
               _loc2_[_loc3_] = "0:" + PetLegendStoneSlot.SS_EMPTY;
            }
            else
            {
               _loc2_[_loc3_] = param1[_loc3_] + ":" + PetLegendStoneSlot.SS_UNLOCKING;
            }
            _loc3_++;
         }
         return new PetLegendStone(_loc2_.join(","));
      }
      
      public function get slots() : Vector.<PetLegendStoneSlot>
      {
         return this._slots;
      }
      
      public function filter(param1:Function) : PetLegendStone
      {
         if(this._filters == null)
         {
            this._filters = new Vector.<Function>();
         }
         this._filters.push(param1);
         return this;
      }
      
      public function find() : Vector.<PetLegendStoneSlot>
      {
         var _loc2_:int = 0;
         var _loc1_:Vector.<PetLegendStoneSlot> = this._slots;
         if(this._filters != null)
         {
            _loc2_ = 0;
            while(_loc2_ < this._filters.length)
            {
               _loc1_ = _loc1_.filter(this._filters[_loc2_]);
               _loc2_++;
            }
            this._filters = null;
         }
         return _loc1_;
      }
      
      public function compute() : int
      {
         return this.find().length;
      }
      
      public function toString() : String
      {
         return this._slots.join(",");
      }
   }
}

