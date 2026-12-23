// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.astrolabe.IAstrolabeService;
   import mmo.interfaces.astrolabe.IAstrolabeTraceDefine;
   
   public class PetAstrolabeTraceSlot
   {
      
      private static var sAstrolabeSvc:IAstrolabeService = null;
      
      private var _isLighted:Boolean;
      
      private var _isTwinkled:Boolean;
      
      private var _defineId:int;
      
      private var _chainIndex:int;
      
      public function PetAstrolabeTraceSlot()
      {
         super();
      }
      
      public static function valuesOf(param1:String, param2:int) : Vector.<PetAstrolabeTraceSlot>
      {
         var _loc6_:PetAstrolabeTraceSlot = null;
         var _loc3_:Array = param1.split("#");
         var _loc4_:Vector.<PetAstrolabeTraceSlot> = new Vector.<PetAstrolabeTraceSlot>(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc6_ = new PetAstrolabeTraceSlot();
            _loc6_.init(_loc3_[_loc5_],param2);
            _loc4_[_loc5_] = _loc6_;
            _loc5_++;
         }
         return _loc4_;
      }
      
      public static function valueOfDefineId(param1:int, param2:Boolean = false) : PetAstrolabeTraceSlot
      {
         var _loc3_:PetAstrolabeTraceSlot = new PetAstrolabeTraceSlot();
         _loc3_.init([param1,1,param2 ? 1 : 0].join(":"),-1);
         return _loc3_;
      }
      
      public function init(param1:String, param2:int) : void
      {
         var _loc3_:Array = param1.split(":");
         this._defineId = parseInt(_loc3_[0]);
         this._isLighted = _loc3_.length >= 2 && _loc3_[1] == "1";
         this._isTwinkled = _loc3_.length >= 3 && _loc3_[2] == "1";
         this._chainIndex = param2;
      }
      
      public function get isLighted() : Boolean
      {
         return this._isLighted;
      }
      
      public function get isTwinkled() : Boolean
      {
         return this._isTwinkled;
      }
      
      public function get chainIndex() : int
      {
         return this._chainIndex;
      }
      
      public function getTraceDefine() : IAstrolabeTraceDefine
      {
         if(sAstrolabeSvc == null)
         {
            sAstrolabeSvc = ServiceContainer.getService(IAstrolabeService);
         }
         return sAstrolabeSvc.getTraceDefine(this._defineId);
      }
      
      public function get pos() : PetAstrolabeTracePos
      {
         return new PetAstrolabeTracePos(this);
      }
   }
}

