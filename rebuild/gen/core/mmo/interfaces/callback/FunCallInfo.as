// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.callback
{
   import mmo.interfaces.IDispose;
   
   public class FunCallInfo implements IDispose
   {
      
      private var _fun:Function;
      
      private var _thisObj:*;
      
      private var _params:Array;
      
      public function FunCallInfo(param1:Function, param2:* = null, param3:Array = null)
      {
         super();
         this._fun = param1;
         this._thisObj = param2;
         this._params = param3;
      }
      
      public function apply(param1:Array = null) : void
      {
         this._fun.apply(this._thisObj,param1);
      }
      
      public function invoke() : void
      {
         this._fun.apply(this._thisObj,this._params);
      }
      
      public function dispose() : void
      {
         this._fun = null;
         this._thisObj = null;
         this._params = null;
      }
   }
}

