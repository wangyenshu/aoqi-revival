// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.astrolabe.enum.AstrolabeTraceLocatedType;
   
   public class PetAstrolabeChain
   {
      
      private var _index:int;
      
      private var _slots:Vector.<PetAstrolabeTraceSlot>;
      
      public function PetAstrolabeChain()
      {
         super();
      }
      
      public static function valuesOf(param1:String) : Vector.<PetAstrolabeChain>
      {
         var _loc5_:PetAstrolabeChain = null;
         var _loc2_:Array = param1.split("|");
         var _loc3_:Vector.<PetAstrolabeChain> = new Vector.<PetAstrolabeChain>(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc5_ = new PetAstrolabeChain();
            _loc5_._index = _loc4_;
            _loc5_._slots = PetAstrolabeTraceSlot.valuesOf(_loc2_[_loc4_],_loc4_);
            _loc3_[_loc4_] = _loc5_;
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function get slots() : Vector.<PetAstrolabeTraceSlot>
      {
         return this._slots;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function containsExclusive() : Boolean
      {
         var _loc1_:PetAstrolabeTraceSlot = null;
         for each(_loc1_ in this._slots)
         {
            if(_loc1_.getTraceDefine().isExclusive)
            {
               return true;
            }
         }
         return false;
      }
      
      public function isCenter() : Boolean
      {
         var _loc1_:PetAstrolabeTraceSlot = null;
         for each(_loc1_ in this._slots)
         {
            if(_loc1_.getTraceDefine().locatedType.isCenter)
            {
               return true;
            }
         }
         return false;
      }
      
      public function checkTraceReachable(param1:PetAstrolabeTraceSlot) : Boolean
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.slots.length)
         {
            if(this.slots[_loc2_] == param1)
            {
               break;
            }
            if(!this.slots[_loc2_].isLighted)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function findTrace(param1:AstrolabeTraceLocatedType) : PetAstrolabeTraceSlot
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.slots.length)
         {
            if(this.slots[_loc2_].getTraceDefine().locatedType == param1)
            {
               return this.slots[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
   }
}

