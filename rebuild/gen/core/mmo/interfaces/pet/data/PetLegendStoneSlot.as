// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.legend.ILegendItemDefine;
   import mmo.interfaces.legend.ILegendItemLevelDefine;
   import mmo.interfaces.legend.ILegendService;
   
   public class PetLegendStoneSlot
   {
      
      public static const SS_EMPTY:int = 0;
      
      public static const SS_LOCKING:int = 1;
      
      public static const SS_UNLOCKING:int = 2;
      
      private static var sLegendSvc:ILegendService = null;
      
      private var _state:int;
      
      private var _level:int;
      
      private var _exp:int;
      
      private var _index:int;
      
      private var _defineId:int;
      
      public function PetLegendStoneSlot()
      {
         super();
      }
      
      public static function valuesOf(param1:String) : Vector.<PetLegendStoneSlot>
      {
         var _loc4_:PetLegendStoneSlot = null;
         var _loc2_:Array = param1.split(",");
         var _loc3_:Vector.<PetLegendStoneSlot> = new Vector.<PetLegendStoneSlot>(_loc2_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc2_.length)
         {
            _loc3_[_loc5_] = new PetLegendStoneSlot();
            _loc3_[_loc5_].init(_loc2_[_loc5_],_loc5_);
            _loc5_++;
         }
         return _loc3_;
      }
      
      public function init(param1:String, param2:int) : void
      {
         var _loc3_:Array = param1.split(":");
         this._defineId = _loc3_[0];
         this._state = _loc3_[1];
         this._level = _loc3_[2] == null ? 5 : int(_loc3_[2]);
         this._exp = _loc3_[3] == null ? 0 : int(_loc3_[3]);
         this._index = param2;
      }
      
      public function get state() : int
      {
         if(this.isEmpty())
         {
            return SS_EMPTY;
         }
         return this._state;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get exp() : int
      {
         return this._exp;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function get defineId() : int
      {
         return this._defineId;
      }
      
      public function isEmpty() : Boolean
      {
         return this._defineId == -1;
      }
      
      public function getLengedItemDefine() : ILegendItemDefine
      {
         if(this.isEmpty())
         {
            throw new Error("This slot is empty. ");
         }
         if(sLegendSvc == null)
         {
            sLegendSvc = ServiceContainer.getService(ILegendService);
         }
         return sLegendSvc.getItemDefine(this._defineId);
      }
      
      public function getLegendItemLevelDefine() : ILegendItemLevelDefine
      {
         return this.getLengedItemDefine().levelDefine(this._level);
      }
      
      public function equals(param1:Object) : Boolean
      {
         if(!(param1 is PetLegendStoneSlot))
         {
            return false;
         }
         if(this === param1)
         {
            return true;
         }
         var _loc2_:PetLegendStoneSlot = param1 as PetLegendStoneSlot;
         return this._defineId === _loc2_._defineId && this._index === _loc2_._index && this._state === _loc2_._state && this._level === _loc2_._level && this._exp === _loc2_._exp;
      }
      
      public function toString() : String
      {
         return this._defineId + ":" + this._state + ":" + this._level + ":" + this._exp;
      }
   }
}

