// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.logicstructs
{
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import mmo.common.DateUtil;
   
   public class CacheDomain
   {
      
      private var _map:Dictionary = new Dictionary();
      
      private var _queue:Vector.<String> = new Vector.<String>();
      
      private var _queueMaxUsage:Vector.<Carrier_CacheDomain> = new Vector.<Carrier_CacheDomain>();
      
      private var _capacity:int;
      
      private var _capacityMaxUsage:int;
      
      private var _cleanDelayCounter:int = 0;
      
      private var _cleanDuration:int = 180000;
      
      public function CacheDomain(param1:int, param2:int)
      {
         super();
         this._capacity = param1;
         this._capacityMaxUsage = param2;
      }
      
      public function hasClass(... rest) : Boolean
      {
         var _loc2_:String = rest[0];
         var _loc3_:String = rest.length > 0 ? rest[1] : _loc2_;
         var _loc4_:Carrier_CacheDomain = this._map[_loc2_];
         return _loc4_ != null && _loc4_.domain.hasDefinition(_loc3_);
      }
      
      public function getClass(... rest) : Class
      {
         var _loc2_:String = rest[0];
         var _loc3_:String = rest.length > 0 ? rest[1] : _loc2_;
         var _loc4_:Carrier_CacheDomain = this._map[_loc2_];
         if(_loc4_ == null)
         {
            return null;
         }
         if(!_loc4_.domain.hasDefinition(_loc3_))
         {
            return null;
         }
         ++_loc4_.counter;
         return _loc4_.domain.getDefinition(_loc3_) as Class;
      }
      
      public function getDomain(param1:String) : ApplicationDomain
      {
         var _loc2_:Carrier_CacheDomain = this._map[param1];
         if(_loc2_ == null)
         {
            _loc2_ = new Carrier_CacheDomain(param1,this.newDomain());
            if(this._capacity > 0)
            {
               if(this._queue.push(param1) >= this._capacity)
               {
                  delete this._map[this._queue.shift()];
               }
               this._map[param1] = _loc2_;
            }
         }
         else
         {
            ++_loc2_.counter;
            if(!_loc2_.isCommon())
            {
               this.tryAddToQueueMaxUsage(_loc2_);
            }
            else if(++this._cleanDelayCounter >= 100)
            {
               this._cleanDelayCounter = 0;
               this.cleanQueueMaxUsage();
            }
         }
         return _loc2_.domain;
      }
      
      private function newDomain() : ApplicationDomain
      {
         return new ApplicationDomain(ApplicationDomain.currentDomain);
      }
      
      private function tryAddToQueueMaxUsage(param1:Carrier_CacheDomain) : void
      {
         var _loc2_:int = this._queue.indexOf(param1.key);
         var _loc3_:Boolean = true;
         if(_loc2_ == -1)
         {
            throw new Error("queue and map not sync.");
         }
         if(this._capacityMaxUsage <= 0)
         {
            _loc3_ = false;
         }
         else if(this._queueMaxUsage.length < this._capacityMaxUsage)
         {
            this._queue.splice(_loc2_,1);
            this._queueMaxUsage.push(param1.markCommon());
         }
         else if(this._queueMaxUsage[this._queueMaxUsage.length - 1].counter < param1.counter)
         {
            this._queue.splice(_loc2_,1);
            this._queueMaxUsage[this._queueMaxUsage.length - 1] = param1.markCommon();
         }
         else
         {
            _loc3_ = false;
         }
         if(_loc3_)
         {
            this.sortQueueMaxUsage();
         }
      }
      
      private function sortQueueMaxUsage() : void
      {
         var _loc3_:Carrier_CacheDomain = null;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         var _loc1_:Vector.<Carrier_CacheDomain> = this._queueMaxUsage;
         var _loc2_:int = 1;
         while(_loc2_ < this._queueMaxUsage.length)
         {
            _loc4_ = false;
            _loc5_ = _loc1_.length - 1;
            while(_loc5_ >= _loc2_)
            {
               if(_loc1_[_loc5_ - 1] < _loc1_[_loc5_])
               {
                  _loc3_ = this._queueMaxUsage[_loc5_ - 1];
                  _loc1_[_loc5_ - 1] = _loc1_[_loc5_];
                  _loc1_[_loc5_] = _loc3_;
                  _loc4_ = true;
               }
               _loc5_--;
            }
            if(!_loc4_)
            {
               break;
            }
            _loc2_++;
         }
      }
      
      private function cleanQueueMaxUsage() : void
      {
         var _loc1_:Number = Number(DateUtil.getServerTimeInMS_SRC());
         var _loc2_:int = 0;
         while(_loc2_ < this._queueMaxUsage.length)
         {
            if(_loc1_ - this._queueMaxUsage[_loc2_].timestamp > this._cleanDuration)
            {
               delete this._map[this._queueMaxUsage.splice(_loc2_,1)[0].key];
               _loc2_--;
            }
            _loc2_++;
         }
      }
   }
}

import flash.system.ApplicationDomain;
import mmo.common.DateUtil;

class Carrier_CacheDomain
{
   
   private var _key:String;
   
   private var _common:Boolean;
   
   private var _domain:ApplicationDomain;
   
   private var _counter:int = 1;
   
   private var _timestamp:Number = DateUtil.getServerTimeInMS_SRC();
   
   public function Carrier_CacheDomain(param1:String, param2:ApplicationDomain)
   {
      super();
      this._key = param1;
      this._domain = param2;
   }
   
   public function get key() : String
   {
      return this._key;
   }
   
   public function get domain() : ApplicationDomain
   {
      return this._domain;
   }
   
   public function get counter() : int
   {
      return this._counter;
   }
   
   public function set counter(param1:int) : void
   {
      this._counter = param1;
      this._timestamp = DateUtil.getServerTimeInMS_SRC();
   }
   
   public function get timestamp() : Number
   {
      return this._timestamp;
   }
   
   public function isCommon() : Boolean
   {
      return this._common;
   }
   
   public function markCommon() : Carrier_CacheDomain
   {
      this._common = true;
      return this;
   }
}
