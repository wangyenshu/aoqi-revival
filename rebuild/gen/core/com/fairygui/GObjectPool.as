// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class GObjectPool
   {
      
      private var _pool:Object;
      
      private var _count:int;
      
      private var _initCallback:Function;
      
      public function GObjectPool()
      {
         super();
         this._pool = {};
      }
      
      public function get initCallback() : Function
      {
         return this._initCallback;
      }
      
      public function set initCallback(param1:Function) : void
      {
         this._initCallback = param1;
      }
      
      public function clear() : void
      {
         var _loc1_:Vector.<GObject> = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         for each(_loc1_ in this._pool)
         {
            _loc2_ = int(_loc1_.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc1_[_loc3_].dispose();
               _loc3_++;
            }
         }
         this._pool = {};
         this._count = 0;
      }
      
      public function get count() : int
      {
         return this._count;
      }
      
      public function getObject(param1:String) : GObject
      {
         param1 = UIPackage.normalizeURL(param1);
         if(param1 == null)
         {
            return null;
         }
         var _loc2_:Vector.<GObject> = this._pool[param1];
         if(_loc2_ != null && Boolean(_loc2_.length))
         {
            --this._count;
            return _loc2_.shift();
         }
         var _loc3_:GObject = UIPackage.createObjectFromURL(param1);
         if(Boolean(_loc3_))
         {
            if(this._initCallback != null)
            {
               this._initCallback(_loc3_);
            }
         }
         return _loc3_;
      }
      
      public function returnObject(param1:GObject) : void
      {
         var _loc2_:String = param1.resourceURL;
         if(!_loc2_)
         {
            return;
         }
         var _loc3_:Vector.<GObject> = this._pool[_loc2_];
         if(_loc3_ == null)
         {
            _loc3_ = new Vector.<GObject>();
            this._pool[_loc2_] = _loc3_;
         }
         ++this._count;
         _loc3_.push(param1);
      }
   }
}

