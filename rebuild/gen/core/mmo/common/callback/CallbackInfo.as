// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.callback
{
   import mmo.interfaces.IDispose;
   
   public class CallbackInfo implements IDispose
   {
      
      public var data:Object;
      
      public var callback:Function;
      
      public var thisObj:*;
      
      public function CallbackInfo(param1:Object, param2:Function, param3:*)
      {
         super();
         this.data = param1;
         this.callback = param2;
         this.thisObj = param3;
      }
      
      public function apply(param1:Array) : void
      {
         this.callback.apply(this.thisObj,param1);
      }
      
      public function dispose() : void
      {
         this.data = null;
         this.callback = null;
         this.thisObj = null;
      }
   }
}

