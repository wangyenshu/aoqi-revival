// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.utils
{
   public class SimpleDispatcher
   {
      
      private var _elements:Array;
      
      private var _dispatching:int;
      
      public function SimpleDispatcher()
      {
         super();
         this._elements = [];
      }
      
      public function addListener(param1:int, param2:Function) : void
      {
         var _loc3_:Array = this._elements[param1];
         if(!_loc3_)
         {
            _loc3_ = [];
            this._elements[param1] = _loc3_;
            _loc3_.push(param2);
         }
         else if(_loc3_.indexOf(param2) == -1)
         {
            _loc3_.push(param2);
         }
      }
      
      public function removeListener(param1:int, param2:Function) : void
      {
         var _loc4_:int = 0;
         var _loc3_:Array = this._elements[param1];
         if(Boolean(_loc3_))
         {
            _loc4_ = _loc3_.indexOf(param2);
            if(_loc4_ != -1)
            {
               _loc3_[_loc4_] = null;
            }
         }
      }
      
      public function hasListener(param1:int) : Boolean
      {
         var _loc2_:Array = this._elements[param1];
         if(Boolean(_loc2_) && _loc2_.length > 0)
         {
            return true;
         }
         return false;
      }
      
      public function dispatch(param1:Object, param2:int) : void
      {
         var _loc4_:Boolean = false;
         var _loc6_:Function = null;
         var _loc3_:Array = this._elements[param2];
         if(!_loc3_ || _loc3_.length == 0)
         {
            return;
         }
         var _loc5_:int = 0;
         ++this._dispatching;
         while(_loc5_ < _loc3_.length)
         {
            _loc6_ = _loc3_[_loc5_];
            if(_loc6_ != null)
            {
               if(_loc6_.length == 1)
               {
                  _loc6_(param1);
               }
               else
               {
                  _loc6_();
               }
            }
            else
            {
               _loc4_ = true;
            }
            _loc5_++;
         }
         --this._dispatching;
         if(_loc4_ && this._dispatching == 0)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc3_.length)
            {
               _loc6_ = _loc3_[_loc5_];
               if(_loc6_ == null)
               {
                  _loc3_.splice(_loc5_,1);
               }
               else
               {
                  _loc5_++;
               }
            }
         }
      }
      
      public function clear() : void
      {
         this._elements.length = 0;
      }
   }
}

