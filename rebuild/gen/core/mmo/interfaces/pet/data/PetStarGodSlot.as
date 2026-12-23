// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.stargod.IStarGodItemService;
   import mmo.interfaces.material.stargod.StarGodItem;
   
   public class PetStarGodSlot
   {
      
      private static const ID_EMPTY:int = 0;
      
      private static const ID_EMPTY_OF_CHANGEABLE:int = -2;
      
      private static const SS_EMPTY_OF_CHANGEABLE:int = -2;
      
      public static const SS_DISABLE:int = -1;
      
      public static const SS_EMPTY:int = 0;
      
      public static const SS_AVAILABLE:int = 1;
      
      public static const SQ_GREEN:int = StarGodItem.QUALITY_STAR_GOD_GREEN;
      
      public static const SQ_BLUE:int = StarGodItem.QUALITY_STAR_GOD_BLUE;
      
      public static const SQ_PURPLE:int = StarGodItem.QUALITY_STAR_GOD_PURPLE;
      
      public static const SQ_GOLD:int = StarGodItem.QUALITY_STAR_GOD_GOLD;
      
      public static const SQ_RED:int = StarGodItem.QUALITY_STAR_GOD_RED;
      
      private var _index:int;
      
      private var _defineId:int;
      
      private var _defineIdSource:int;
      
      private var _level:int;
      
      private var _changeable:Boolean;
      
      public function PetStarGodSlot()
      {
         super();
      }
      
      public static function valueOf(param1:String, param2:int) : PetStarGodSlot
      {
         var _loc5_:Array = null;
         var _loc3_:PetStarGodSlot = new PetStarGodSlot();
         var _loc4_:String = param1;
         if(param1 == SS_DISABLE.toString() || param1 == SS_EMPTY.toString())
         {
            _loc4_ = "0:1";
         }
         else if(param1 == SS_EMPTY_OF_CHANGEABLE.toString())
         {
            _loc4_ = ID_EMPTY_OF_CHANGEABLE + ":1";
         }
         else
         {
            _loc5_ = param1.split(":");
            if(_loc5_.length == 4)
            {
               _loc4_ = [_loc5_[0],_loc5_[1],_loc5_[2]].join(":");
            }
            if(_loc5_.length == 3 && parseInt(_loc5_[2]) <= 0)
            {
               _loc4_ = [_loc5_[0],_loc5_[1]].join(":");
            }
         }
         _loc3_.init(_loc4_);
         _loc3_._index = param2;
         return _loc3_;
      }
      
      public static function valuesOf(param1:String) : Vector.<PetStarGodSlot>
      {
         var _loc2_:Array = param1.split("#");
         var _loc3_:Vector.<PetStarGodSlot> = new Vector.<PetStarGodSlot>(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_[_loc4_] = valueOf(_loc2_[_loc4_],_loc4_);
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function init(param1:String) : void
      {
         var _loc2_:Array = param1.split(":");
         var _loc3_:int = parseInt(_loc2_[0]);
         this._level = parseInt(_loc2_[1]);
         if(_loc3_ == ID_EMPTY)
         {
            this._defineId = ID_EMPTY;
            this._defineIdSource = -1;
            this._changeable = false;
         }
         else if(_loc3_ == ID_EMPTY_OF_CHANGEABLE)
         {
            this._defineId = ID_EMPTY_OF_CHANGEABLE;
            this._defineIdSource = -1;
            this._changeable = true;
         }
         else
         {
            this._defineId = _loc3_;
            this._defineIdSource = -1;
            this._changeable = false;
            if(_loc2_.length >= 3)
            {
               this._defineIdSource = parseInt(_loc2_[2]);
               this._changeable = this.getStarGodItemSvc().getStarGodItemById(this._defineIdSource).changeable;
            }
         }
      }
      
      public function get state() : int
      {
         if(this.isEmpty())
         {
            return this.isChangeable() ? SS_EMPTY_OF_CHANGEABLE : SS_EMPTY;
         }
         return SS_AVAILABLE;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function get defineId() : int
      {
         this.checkState();
         return this._defineId;
      }
      
      public function get defineIdSource() : int
      {
         this.checkState();
         if(!this.isChangeable())
         {
            throw new Error("It\'s not a changeable star god.");
         }
         return this._defineIdSource;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get isMaxLevel() : Boolean
      {
         return false;
      }
      
      public function get exp() : int
      {
         return 0;
      }
      
      public function get quality() : int
      {
         return this.getStarGodItem().quality;
      }
      
      public function isAvalible() : Boolean
      {
         return !this.isEmpty();
      }
      
      public function isAvailable() : Boolean
      {
         return !this.isEmpty();
      }
      
      public function isEmpty() : Boolean
      {
         return this._defineId == ID_EMPTY || this._defineId == ID_EMPTY_OF_CHANGEABLE;
      }
      
      public function isChangeable() : Boolean
      {
         return this._changeable;
      }
      
      public function getStarGodItem() : StarGodItem
      {
         return this.getStarGodItemSvc().getStarGodItemById(this.defineId);
      }
      
      public function getStarGodItemSource() : StarGodItem
      {
         return this.getStarGodItemSvc().getStarGodItemById(this.defineIdSource);
      }
      
      public function toString() : String
      {
         if(this.isEmpty())
         {
            return (this.isChangeable() ? ID_EMPTY_OF_CHANGEABLE : ID_EMPTY) + ":" + this._level;
         }
         return this._defineId + ":" + this._level + ":" + this._defineIdSource;
      }
      
      private function getStarGodItemSvc() : IStarGodItemService
      {
         return ServiceContainer.getService(IStarGodItemService);
      }
      
      private function checkState() : void
      {
         if(this.isEmpty())
         {
            throw new Error("This slot is empty. ");
         }
      }
   }
}

