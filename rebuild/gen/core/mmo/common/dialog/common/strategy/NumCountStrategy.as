// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import mmo.util.component.numcount.NumCount;
   import mmo.util.component.numcount.NumCountEvent;
   
   public class NumCountStrategy extends DialogStrategy
   {
      
      private var _updateCall:Function;
      
      private var _numCount:NumCount;
      
      private var _margin:int;
      
      private var _initArguments:Array;
      
      public function NumCountStrategy(param1:Function = null)
      {
         super();
         this._updateCall = param1;
      }
      
      public function initNumCount(param1:int = 999, param2:int = 1, param3:int = -1, param4:int = 1, param5:* = null) : void
      {
         if(Boolean(this._numCount))
         {
            return;
         }
         if(!this.inited)
         {
            this._initArguments = arguments;
            if(param5 != null)
            {
               this.init(param5);
            }
            return;
         }
         this._margin = param4;
         if(param5 == null)
         {
            param5 = res;
         }
         if(param1 < param2)
         {
            param1 = param2;
         }
         param1 = this.correctValue(param1);
         param2 = this.correctValue(param2);
         var _loc7_:* = setRes.getChild([param5,"btnAdd"]);
         if(_loc7_ == null)
         {
            _loc7_ = setRes.getChild([param5,"btnR"]);
         }
         var _loc8_:* = setRes.getChild([param5,"btnReduce"]);
         if(_loc8_ == null)
         {
            _loc8_ = setRes.getChild([param5,"btnL"]);
         }
         this._numCount = new NumCount(_loc7_,_loc8_,setRes.getChild([param5,"txtNum"]),param1,param2,true,param3,param4);
         this._numCount.addEventListener(NumCountEvent.VALUE_UPDATE,this.onNumCountUpdate);
         this.onNumCountUpdate(null);
      }
      
      override public function init(param1:*) : void
      {
         if(this.inited)
         {
            return;
         }
         super.init(param1);
         this.initNumCount.apply(this,this._initArguments);
      }
      
      public function get value() : int
      {
         return this._numCount.value;
      }
      
      public function changeValue(param1:int) : void
      {
         this._numCount.value = this.correctValue(param1);
      }
      
      public function changeMinValue(param1:int) : void
      {
         this._numCount.minValue = param1;
      }
      
      public function changeMaxValue(param1:int) : void
      {
         this._numCount.maxValue = param1;
      }
      
      private function onNumCountUpdate(param1:NumCountEvent) : void
      {
         this._numCount.value = this.correctValue(this._numCount.value);
         if(this._updateCall != null)
         {
            this._updateCall.apply(null,[this._numCount.value]);
         }
      }
      
      private function correctValue(param1:int) : int
      {
         var _loc2_:int = param1 % this._margin;
         if(_loc2_ != 0)
         {
            param1 += this._margin - _loc2_;
         }
         return param1;
      }
      
      override public function dispose() : void
      {
         if(this._numCount != null)
         {
            this._numCount.removeEventListener(NumCountEvent.VALUE_UPDATE,this.onNumCountUpdate);
            this._numCount.dispose();
            this._numCount = null;
         }
      }
   }
}

