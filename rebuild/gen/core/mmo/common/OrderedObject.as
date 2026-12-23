// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.utils.Proxy;
   import flash.utils.flash_proxy;
   
   use namespace flash_proxy;
   
   public dynamic class OrderedObject extends Proxy
   {
      
      private var _content:Object = {};
      
      private var _contentByIndex:Array = [];
      
      public function OrderedObject()
      {
         super();
      }
      
      override flash_proxy function deleteProperty(param1:*) : Boolean
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc2_:Boolean = delete this._content[param1];
         if(_loc2_)
         {
            _loc3_ = int(this._contentByIndex.length);
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               if(this._contentByIndex[_loc4_] == param1)
               {
                  this._contentByIndex.splice(_loc4_,1);
                  break;
               }
               _loc4_++;
            }
         }
         return _loc2_;
      }
      
      override flash_proxy function getProperty(param1:*) : *
      {
         return this._content[param1];
      }
      
      override flash_proxy function hasProperty(param1:*) : Boolean
      {
         return this._content.hasOwnProperty(param1);
      }
      
      override flash_proxy function nextName(param1:int) : String
      {
         return this._contentByIndex[param1 - 1];
      }
      
      override flash_proxy function nextNameIndex(param1:int) : int
      {
         if(param1 < this._contentByIndex.length)
         {
            return param1 + 1;
         }
         return 0;
      }
      
      override flash_proxy function nextValue(param1:int) : *
      {
         return this._content[this._contentByIndex[param1 - 1]];
      }
      
      override flash_proxy function setProperty(param1:*, param2:*) : void
      {
         this._content[param1] = param2;
         this._contentByIndex.splice(0,0,param1);
      }
      
      public function length() : int
      {
         return this._contentByIndex.length;
      }
      
      public function toString() : String
      {
         var _loc2_:* = undefined;
         var _loc1_:String = "";
         for(_loc2_ in this._content)
         {
            _loc1_ += "[" + _loc2_ + "] ->" + "[" + this._content[_loc2_] + "]\n";
         }
         return _loc1_;
      }
   }
}

