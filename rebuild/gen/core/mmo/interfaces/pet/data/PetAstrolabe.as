// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetAstrolabe
   {
      
      private static const MAX_TWINKLE_NUM_AFTER_BREAKTHROUGH:int = 3;
      
      private static const EXTRA_POWER_BREAKTHROUGH:int = 150;
      
      public static function FT_TRACE_JUNIOR(param1:PetAstrolabeChain, param2:PetAstrolabeTraceSlot, ... rest):Boolean
      {
         return param2.getTraceDefine().locatedType.isCenter || param2.getTraceDefine().locatedType.isJunior;
      }
      public static function FT_TRACE_SENIOR(param1:PetAstrolabeChain, param2:PetAstrolabeTraceSlot, ... rest):Boolean
      {
         return param2.getTraceDefine().locatedType.isSenior;
      }
      public static function FT_TRACE_EXCLUSIVE(param1:PetAstrolabeChain, param2:PetAstrolabeTraceSlot, ... rest):Boolean
      {
         return param2.getTraceDefine().isExclusive;
      }
      public static function FT_TRACE_NOT_EXCLUSIVE(param1:PetAstrolabeChain, param2:PetAstrolabeTraceSlot, ... rest):Boolean
      {
         return !param2.getTraceDefine().isExclusive;
      }
      public static function FT_TRACE_LIGHT(param1:PetAstrolabeChain, param2:PetAstrolabeTraceSlot, ... rest):Boolean
      {
         return param2.isLighted;
      }
      public static function FT_TRACE_NOT_LIGHT(param1:PetAstrolabeChain, param2:PetAstrolabeTraceSlot, ... rest):Boolean
      {
         return !param2.isLighted;
      }
      public static function FT_TRACE_TWINKLE(param1:PetAstrolabeChain, param2:PetAstrolabeTraceSlot, ... rest):Boolean
      {
         return param2.isTwinkled;
      }
      public static function FT_TRACE_NOT_TWINKLE(param1:PetAstrolabeChain, param2:PetAstrolabeTraceSlot, ... rest):Boolean
      {
         return !param2.isTwinkled;
      }
      public static function FT_CHAIN_EXCLUSIVE(param1:PetAstrolabeChain, ... rest):Boolean
      {
         return param1.containsExclusive();
      }
      public static function FT_CHAIN_NOT_EXCLUSIVE(param1:PetAstrolabeChain, ... rest):Boolean
      {
         return !param1.containsExclusive();
      }
      private var _chains:Vector.<PetAstrolabeChain>;
      
      private var _filters:Vector.<Function> = new Vector.<Function>();
      
      public function PetAstrolabe(param1:String)
      {
         super();
         this._chains = PetAstrolabeChain.valuesOf(param1);
      }
      
      public function get chains() : Vector.<PetAstrolabeChain>
      {
         return this._chains;
      }
      
      public function filter(param1:Function) : PetAstrolabe
      {
         if(this._filters == null)
         {
            this._filters = new Vector.<Function>();
         }
         this._filters.push(param1);
         return this;
      }
      
      public function findTraces() : Vector.<PetAstrolabeTraceSlot>
      {
         var _loc2_:PetAstrolabeChain = null;
         var _loc3_:PetAstrolabeTraceSlot = null;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         var _loc1_:Vector.<PetAstrolabeTraceSlot> = new Vector.<PetAstrolabeTraceSlot>();
         for each(_loc2_ in this._chains)
         {
            for each(_loc3_ in _loc2_.slots)
            {
               _loc4_ = true;
               _loc5_ = 0;
               while(_loc5_ < this._filters.length)
               {
                  _loc4_ &&= Boolean(this._filters[_loc5_](_loc2_,_loc3_));
                  _loc5_++;
               }
               _loc4_ && _loc1_.push(_loc3_);
            }
         }
         this._filters = new Vector.<Function>();
         return _loc1_;
      }
      
      public function findChains() : Vector.<PetAstrolabeChain>
      {
         var _loc2_:PetAstrolabeChain = null;
         var _loc3_:Boolean = false;
         var _loc4_:int = 0;
         var _loc1_:Vector.<PetAstrolabeChain> = new Vector.<PetAstrolabeChain>();
         for each(_loc2_ in this._chains)
         {
            _loc3_ = true;
            _loc4_ = 0;
            while(_loc4_ < this._filters.length)
            {
               _loc3_ &&= Boolean(this._filters[_loc4_](_loc2_));
               _loc4_++;
            }
            _loc3_ && _loc1_.push(_loc2_);
         }
         this._filters = new Vector.<Function>();
         return _loc1_;
      }
      
      public function getCurrentBattlePower() : int
      {
         var bp:int = 0;
         var num:int = 0;
         bp = 0;
         this.findTraces().forEach(function(param1:PetAstrolabeTraceSlot, ... rest):void
         {
            if(param1.isLighted)
            {
               bp += param1.getTraceDefine().battlePower;
               if(param1.isTwinkled)
               {
                  ++num;
               }
            }
         });
         if(num >= MAX_TWINKLE_NUM_AFTER_BREAKTHROUGH)
         {
            bp += EXTRA_POWER_BREAKTHROUGH;
         }
         return bp;
      }
      
      public function getMaxBattlePower() : int
      {
         var bp:int = 0;
         bp = 0;
         this.findTraces().forEach(function(param1:PetAstrolabeTraceSlot, ... rest):void
         {
            bp += param1.getTraceDefine().battlePower;
         });
         return bp;
      }
      
      public function findTraceByPos(param1:PetAstrolabeTracePos) : PetAstrolabeTraceSlot
      {
         return this._chains[param1.chainIndex].findTrace(param1.locatedType);
      }
   }
}

