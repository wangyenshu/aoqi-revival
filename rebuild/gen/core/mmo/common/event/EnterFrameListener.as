// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.event
{
   internal class EnterFrameListener
   {
      
      private var _func:Function;
      
      private var _params:Array;
      
      private var _frameRate:int;
      
      private var _key:uint;
      
      public function EnterFrameListener(param1:Function, param2:Array, param3:int, param4:uint)
      {
         super();
         this._func = param1;
         this._params = param2;
         this._frameRate = param3;
         this._key = param4;
      }
      
      public function get func() : Function
      {
         return this._func;
      }
      
      public function get params() : Array
      {
         return this._params;
      }
      
      public function get frameRate() : int
      {
         return this._frameRate;
      }
      
      public function get key() : uint
      {
         return this._key;
      }
   }
}

