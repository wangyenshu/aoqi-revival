// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetStarGod
   {
      
      public static function FT_QUALITY_GOLD(param1:PetStarGodSlot, ... rest):Boolean
      {
         return param1.isAvailable() && param1.quality == PetStarGodSlot.SQ_GOLD;
      }
      public static function FT_QUALITY_GOLD_OR_ABOVE(param1:PetStarGodSlot, ... rest):Boolean
      {
         return param1.isAvailable() && param1.quality >= PetStarGodSlot.SQ_GOLD;
      }
      public static function FT_QUALITY_RED(param1:PetStarGodSlot, ... rest):Boolean
      {
         return param1.isAvailable() && param1.quality == PetStarGodSlot.SQ_RED;
      }
      public static function FT_QUALITY_RED_OR_ABOVE(param1:PetStarGodSlot, ... rest):Boolean
      {
         return param1.isAvailable() && param1.quality >= PetStarGodSlot.SQ_RED;
      }
      public static function FT_LEVEL_MAX(param1:PetStarGodSlot, ... rest):Boolean
      {
         return param1.isAvailable() && param1.level == 6;
      }
      public static function FT_LEVEL_NOT_MAX(param1:PetStarGodSlot, ... rest):Boolean
      {
         return param1.isAvailable() && param1.level < 6;
      }
      public static function FT_STATE_EMPTY(param1:PetStarGodSlot, ... rest):Boolean
      {
         return param1.state == PetStarGodSlot.SS_EMPTY;
      }
      public static function FT_CHANGEABLE(param1:PetStarGodSlot, ... rest):Boolean
      {
         return param1.isChangeable();
      }
      public static function FT_NOT_CHANGEABLE(param1:PetStarGodSlot, ... rest):Boolean
      {
         return !param1.isChangeable();
      }
      private var _slots:Vector.<PetStarGodSlot>;
      
      private var _filters:Vector.<Function> = null;
      
      public function PetStarGod(param1:String)
      {
         super();
         this._slots = PetStarGodSlot.valuesOf(param1);
      }
      
      public function get slots() : Vector.<PetStarGodSlot>
      {
         return this._slots;
      }
      
      public function filter(param1:Function) : PetStarGod
      {
         if(this._filters == null)
         {
            this._filters = new Vector.<Function>();
         }
         this._filters.push(param1);
         return this;
      }
      
      public function find() : Vector.<PetStarGodSlot>
      {
         var _loc2_:int = 0;
         var _loc1_:Vector.<PetStarGodSlot> = this._slots;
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
      
      public function anyMatch() : Boolean
      {
         return this.find().length > 0;
      }
      
      public function allMatch() : Boolean
      {
         return this.find().length >= this._slots.length;
      }
      
      public function noneMatch() : Boolean
      {
         return this.find().length <= 0;
      }
      
      public function toString() : String
      {
         return this._slots.join("#");
      }
   }
}

