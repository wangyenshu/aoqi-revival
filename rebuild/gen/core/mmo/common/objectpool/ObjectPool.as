// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.objectpool
{
   public class ObjectPool
   {
      
      private var _factory:IObjectPoolFactory;
      
      private var _initSize:int;
      
      private var _currSize:int;
      
      private var _usageCount:int;
      
      private var _grow:Boolean = true;
      
      private var _head:ObjectNode;
      
      private var _tail:ObjectNode;
      
      private var _emptyNode:ObjectNode;
      
      private var _allocNode:ObjectNode;
      
      public function ObjectPool(param1:Boolean = false)
      {
         super();
         this._grow = param1;
      }
      
      public function deconstruct() : void
      {
         var _loc2_:ObjectNode = null;
         var _loc1_:ObjectNode = this._head;
         while(Boolean(_loc1_))
         {
            _loc2_ = _loc1_.next;
            _loc1_.next = null;
            _loc1_.data = null;
            _loc1_ = _loc2_;
         }
         this._head = null;
         this._tail = null;
         this._emptyNode = null;
         this._allocNode = null;
      }
      
      public function get size() : int
      {
         return this._currSize;
      }
      
      public function get usageCount() : int
      {
         return this._usageCount;
      }
      
      public function get wasteCount() : int
      {
         return this._currSize - this._usageCount;
      }
      
      public function get object() : *
      {
         var _loc1_:ObjectNode = null;
         var _loc2_:ObjectNode = null;
         var _loc3_:ObjectNode = null;
         var _loc4_:int = 0;
         var _loc5_:* = undefined;
         if(this._usageCount == this._currSize)
         {
            if(this._grow)
            {
               this._currSize += this._initSize;
               _loc1_ = this._tail;
               _loc2_ = this._tail;
               _loc4_ = 0;
               while(_loc4_ < this._initSize)
               {
                  _loc3_ = new ObjectNode();
                  _loc3_.data = this._factory.create();
                  _loc2_.next = _loc3_;
                  _loc2_ = _loc3_;
                  _loc4_++;
               }
               this._tail = _loc2_;
               this._tail.next = this._emptyNode = this._head;
               this._allocNode = _loc1_.next;
               return this.object;
            }
            throw new Error("Object Pool Overflowed.");
         }
         _loc5_ = this._allocNode.data;
         this._allocNode.data = null;
         this._allocNode = this._allocNode.next;
         ++this._usageCount;
         return _loc5_;
      }
      
      public function set object(param1:*) : void
      {
         if(this._usageCount > 0)
         {
            --this._usageCount;
            this._emptyNode.data = param1;
            this._emptyNode = this._emptyNode.next;
         }
      }
      
      public function set factory(param1:IObjectPoolFactory) : void
      {
         this._factory = param1;
      }
      
      public function allocate(param1:int, param2:Class = null) : void
      {
         var _loc3_:ObjectNode = null;
         this.deconstruct();
         if(param2 != null)
         {
            this._factory = new SimpleFactory(param2);
         }
         else if(!this._factory)
         {
            throw new Error("Nothing to Constrct in Object Poo");
         }
         this._initSize = this._currSize = param1;
         this._head = new ObjectNode();
         this._head.data = this._factory.create();
         this._tail = this._head;
         var _loc4_:int = 1;
         while(_loc4_ < this._initSize)
         {
            _loc3_ = new ObjectNode();
            _loc3_.data = this._factory.create();
            _loc3_.next = this._head;
            this._head = _loc3_;
            _loc4_++;
         }
         this._emptyNode = this._head;
         this._allocNode = this._head;
         this._tail.next = this._head;
      }
      
      public function callback(param1:String, param2:Array) : void
      {
         var _loc3_:ObjectNode = this._head;
         while(_loc3_ != null)
         {
            _loc3_.data[param1].apply(_loc3_.data,param2);
            if(_loc3_ == this._tail)
            {
               break;
            }
            _loc3_ = _loc3_.next;
         }
      }
      
      public function purge() : void
      {
         var _loc3_:Array = null;
         var _loc4_:ObjectNode = null;
         var _loc5_:ObjectNode = null;
         var _loc6_:int = 0;
         var _loc1_:int = 0;
         var _loc2_:ObjectNode = null;
         if(this._usageCount == 0)
         {
            if(this._currSize == this._initSize)
            {
               return;
            }
            if(this._currSize > this._initSize)
            {
               _loc1_ = 0;
               _loc2_ = this._head;
               while(++_loc1_ < this._initSize)
               {
                  _loc2_ = _loc2_.next;
               }
               this._tail = _loc2_;
               this._allocNode = this._emptyNode = this._head;
               this._currSize = this._initSize;
               return;
            }
         }
         else
         {
            _loc3_ = [];
            _loc2_ = this._head;
            while(Boolean(_loc2_))
            {
               if(!_loc2_.data)
               {
                  _loc3_[int(_loc1_++)] = _loc2_;
               }
               if(_loc2_ == this._tail)
               {
                  break;
               }
               _loc2_ = _loc2_.next;
            }
            this._currSize = _loc3_.length;
            this._usageCount = this._currSize;
            this._head = this._tail = _loc3_[0];
            _loc1_ = 1;
            while(_loc1_ < this._currSize)
            {
               _loc2_ = _loc3_[_loc1_];
               _loc2_.next = this._head;
               this._head = _loc2_;
               _loc1_++;
            }
            this._emptyNode = this._allocNode = this._head;
            this._tail.next = this._head;
            if(this._usageCount < this._initSize)
            {
               this._currSize = this._initSize;
               _loc4_ = this._tail;
               _loc5_ = this._tail;
               _loc6_ = this._initSize - this._usageCount;
               _loc1_ = 0;
               while(_loc1_ < _loc6_)
               {
                  _loc2_ = new ObjectNode();
                  _loc2_.data = this._factory.create();
                  _loc5_.next = _loc2_;
                  _loc5_ = _loc2_;
                  _loc1_++;
               }
               this._tail = _loc5_;
               this._tail.next = this._emptyNode = this._head;
               this._allocNode = _loc4_.next;
            }
         }
      }
   }
}

