// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   import flash.utils.Dictionary;
   import mmo.interfaces.IDispose;
   
   public class Cache implements IDispose
   {
      
      private var _map:Dictionary = new Dictionary();
      
      private var _capacity:int;
      
      private var _size:int = 0;
      
      private var _disposeFunc:Function;
      
      private var _queueMode:Boolean;
      
      private var _noC:int = 0;
      
      public function Cache(param1:int, param2:Function = null, param3:Boolean = false)
      {
         super();
         this._capacity = param1;
         this._disposeFunc = param2;
         this._queueMode = param3;
      }
      
      public function getOrCreate(param1:String, param2:Function) : *
      {
         var _loc3_:Carrier_Cache = this._map[param1];
         if(_loc3_ != null)
         {
            _loc3_.no = ++this._noC;
            _loc3_.counter += 1;
         }
         else
         {
            if(this._size >= this._capacity)
            {
               this.reduce();
            }
            this._size += 1;
            this._map[param1] = _loc3_ = new Carrier_Cache(param2(),++this._noC);
         }
         return _loc3_.data;
      }
      
      public function dispose() : void
      {
         var _loc1_:String = null;
         if(this._disposeFunc != null)
         {
            for(_loc1_ in this._map)
            {
               this._disposeFunc.call(null,(this._map[_loc1_] as Carrier_Cache).data);
            }
         }
         this._map = new Dictionary();
         this._size = 0;
      }
      
      private function reduce() : void
      {
         var e:Carrier_Cache;
         var prop:String = null;
         var arr:Array = [];
         for(prop in this._map)
         {
            arr.push(prop);
         }
         if(arr.length == 0)
         {
            return;
         }
         if(this._queueMode)
         {
            arr.sort(function(param1:String, param2:String):int
            {
               return (_map[param2] as Carrier_Cache).no - (_map[param1] as Carrier_Cache).no;
            });
         }
         else
         {
            arr.sort(function(param1:String, param2:String):int
            {
               return (_map[param2] as Carrier_Cache).counter - (_map[param1] as Carrier_Cache).counter;
            });
         }
         e = this._map[arr[arr.length - 1]];
         if(this._disposeFunc != null)
         {
            this._disposeFunc.call(null,e.data);
         }
         this._size -= 1;
         delete this._map[arr[arr.length - 1]];
         arr.splice(arr.length - 1,1);
      }
   }
}

class Carrier_Cache
{
   
   public var data:*;
   
   public var counter:int = 1;
   
   public var no:int;
   
   public function Carrier_Cache(param1:*, param2:int)
   {
      super();
      this.data = param1;
      this.no = param2;
   }
}
