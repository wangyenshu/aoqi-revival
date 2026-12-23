// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.fragment
{
   import mmo.common.aoqi.reward.fragment.varieties.ActRewardFragmentLimited;
   import mmo.common.aoqi.reward.helper.ActRewardElementsHelper;
   import mmo.loader.common.datastructures.HashMap;
   
   public class ActRewardFragmentCollection
   {
      
      private var _collection:HashMap;
      
      public function ActRewardFragmentCollection()
      {
         super();
         this._collection = new HashMap();
      }
      
      public function tryAddAny(param1:String, param2:*) : void
      {
         var _loc3_:Boolean = this.isKeyOfServerParams(param1);
         param1 = param1.replace(/_key$/,"");
         if(!this.hasFrag(param1))
         {
            this.tryAddFrag(param1,param2);
         }
         if(_loc3_)
         {
            this.tryFillServerKey(param1,param2);
         }
         else
         {
            this.tryFillConfig(param1,param2);
         }
      }
      
      private function tryAddFrag(param1:String, param2:*) : void
      {
         this._collection.add(param1,ActRewardFragmentFactory.create(param1));
      }
      
      private function tryFillConfig(param1:String, param2:*) : void
      {
         this.getFrag(param1).setConfig(param2);
      }
      
      private function tryFillServerKey(param1:String, param2:String) : void
      {
         this.getFrag(param1).bindServerKey(param2);
      }
      
      public function addFrag(param1:String, param2:IActRewardFragment) : void
      {
         this._collection.add(param1,param2);
      }
      
      public function hasFrag(param1:String) : Boolean
      {
         return this._collection.containsKey(param1);
      }
      
      public function getFrag(param1:String) : IActRewardFragment
      {
         if(this.hasFrag(param1))
         {
            return this._collection.getValue(param1);
         }
         throw new Error("there is no IFragment with the key of: " + param1);
      }
      
      public function getFrags(... rest) : Array
      {
         var elements:Array = rest;
         return this._collection.getKeys().filter(function(param1:String, ... rest):Boolean
         {
            return ActRewardElementsHelper.checkElements(param1,elements);
         }).map(function(param1:String, ... rest):IActRewardFragment
         {
            return getFrag(param1);
         });
      }
      
      public function forEach(param1:Function) : void
      {
         var each2:Function = param1;
         this._collection.each2(function(param1:*, param2:*):void
         {
            each2(param1,param2);
         });
      }
      
      public function afterRewardClaimed(param1:int = 1) : void
      {
         var times:int = param1;
         this.forEach(function(param1:String, param2:IActRewardFragment):void
         {
            if(param2 is ActRewardFragmentLimited)
            {
               param2.selfChange(times);
            }
         });
      }
      
      public function isKeyOfServerParams(param1:String) : Boolean
      {
         return param1.match(/_key$/);
      }
   }
}

