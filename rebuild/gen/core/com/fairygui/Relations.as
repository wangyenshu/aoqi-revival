// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class Relations
   {
      
      private static const RELATION_NAMES:Array = ["left-left","left-center","left-right","center-center","right-left","right-center","right-right","top-top","top-middle","top-bottom","middle-middle","bottom-top","bottom-middle","bottom-bottom","width-width","height-height","leftext-left","leftext-right","rightext-left","rightext-right","topext-top","topext-bottom","bottomext-top","bottomext-bottom"];
      
      private var _owner:GObject;
      
      private var _items:Vector.<RelationItem>;
      
      public var handling:GObject;
      
      internal var sizeDirty:Boolean;
      
      public function Relations(param1:GObject)
      {
         super();
         this._owner = param1;
         this._items = new Vector.<RelationItem>();
      }
      
      public function add(param1:GObject, param2:int, param3:Boolean = false) : void
      {
         var _loc4_:RelationItem = null;
         var _loc5_:RelationItem = null;
         for each(_loc4_ in this._items)
         {
            if(_loc4_.target == param1)
            {
               _loc4_.add(param2,param3);
               return;
            }
         }
         _loc5_ = new RelationItem(this._owner);
         _loc5_.target = param1;
         _loc5_.add(param2,param3);
         this._items.push(_loc5_);
      }
      
      private function addItems(param1:GObject, param2:String) : void
      {
         var _loc4_:String = null;
         var _loc5_:Boolean = false;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc9_:int = 0;
         var _loc3_:Array = param2.split(",");
         var _loc8_:RelationItem = new RelationItem(this._owner);
         _loc8_.target = param1;
         _loc6_ = 0;
         while(_loc6_ < 2)
         {
            _loc4_ = _loc3_[_loc6_];
            if(_loc4_)
            {
               if(_loc4_.charAt(_loc4_.length - 1) == "%")
               {
                  _loc4_ = _loc4_.substr(0,_loc4_.length - 1);
                  _loc5_ = true;
               }
               else
               {
                  _loc5_ = false;
               }
               _loc9_ = _loc4_.indexOf("-");
               if(_loc9_ == -1)
               {
                  _loc4_ = _loc4_ + "-" + _loc4_;
               }
               _loc7_ = RELATION_NAMES.indexOf(_loc4_);
               if(_loc7_ == -1)
               {
                  throw new Error("invalid relation type");
               }
               _loc8_.internalAdd(_loc7_,_loc5_);
            }
            _loc6_++;
         }
         this._items.push(_loc8_);
      }
      
      public function remove(param1:GObject, param2:int) : void
      {
         var _loc5_:RelationItem = null;
         var _loc3_:int = int(this._items.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._items[_loc4_];
            if(_loc5_.target == param1)
            {
               _loc5_.remove(param2);
               if(_loc5_.isEmpty)
               {
                  _loc5_.dispose();
                  this._items.splice(_loc4_,1);
                  _loc3_--;
               }
               else
               {
                  _loc4_++;
               }
            }
            else
            {
               _loc4_++;
            }
         }
      }
      
      public function contains(param1:GObject) : Boolean
      {
         var _loc2_:RelationItem = null;
         for each(_loc2_ in this._items)
         {
            if(_loc2_.target == param1)
            {
               return true;
            }
         }
         return false;
      }
      
      public function clearFor(param1:GObject) : void
      {
         var _loc4_:RelationItem = null;
         var _loc2_:int = int(this._items.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._items[_loc3_];
            if(_loc4_.target == param1)
            {
               _loc4_.dispose();
               this._items.splice(_loc3_,1);
               _loc2_--;
            }
            else
            {
               _loc3_++;
            }
         }
      }
      
      public function clearAll() : void
      {
         var _loc1_:RelationItem = null;
         for each(_loc1_ in this._items)
         {
            _loc1_.dispose();
         }
         this._items.length = 0;
      }
      
      public function copyFrom(param1:Relations) : void
      {
         var _loc3_:RelationItem = null;
         var _loc4_:RelationItem = null;
         this.clearAll();
         var _loc2_:Vector.<RelationItem> = param1._items;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = new RelationItem(this._owner);
            _loc4_.copyFrom(_loc3_);
            this._items.push(_loc4_);
         }
      }
      
      public function dispose() : void
      {
         this.clearAll();
      }
      
      public function onOwnerSizeChanged(param1:Number, param2:Number, param3:Boolean) : void
      {
         var _loc4_:RelationItem = null;
         if(this._items.length == 0)
         {
            return;
         }
         for each(_loc4_ in this._items)
         {
            _loc4_.applyOnSelfResized(param1,param2,param3);
         }
      }
      
      public function ensureRelationsSizeCorrect() : void
      {
         var _loc1_:RelationItem = null;
         if(this._items.length == 0)
         {
            return;
         }
         this.sizeDirty = false;
         for each(_loc1_ in this._items)
         {
            _loc1_.target.ensureSizeCorrect();
         }
      }
      
      final public function get empty() : Boolean
      {
         return this._items.length == 0;
      }
      
      public function setup(param1:XML) : void
      {
         var _loc3_:String = null;
         var _loc4_:GObject = null;
         var _loc5_:XML = null;
         var _loc2_:XMLList = param1.relation;
         for each(_loc5_ in _loc2_)
         {
            _loc3_ = _loc5_.@target;
            if(Boolean(this._owner.parent))
            {
               if(Boolean(_loc3_))
               {
                  _loc4_ = this._owner.parent.getChildById(_loc3_);
               }
               else
               {
                  _loc4_ = this._owner.parent;
               }
            }
            else
            {
               _loc4_ = GComponent(this._owner).getChildById(_loc3_);
            }
            if(Boolean(_loc4_))
            {
               this.addItems(_loc4_,_loc5_.@sidePair);
            }
         }
      }
   }
}

